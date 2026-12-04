package App::Web;

use 5.026003;
use strict;
use warnings;

use File::Spec;
use App::Files;

sub new {
    my ($class, %args) = @_;

    die 'Project root required' unless defined $args{root} && length $args{root};
    die 'Valid asset mode required' unless defined $args{asset_mode}
        && ($args{asset_mode} eq 'cdn' || $args{asset_mode} eq 'static');

    return bless {
        root       => $args{root},
        asset_mode => $args{asset_mode},
    }, $class;
}

sub dispatch {
    my ($self, $request) = @_;

    my $method = $request->{method} // '';
    my $path   = $request->{path} // '';
    my $hx     = ($request->{hx_request} // '') eq 'true';

    if ($method ne 'GET' && $method ne 'HEAD') {
        return $self->_response('405 Method Not Allowed',
            $self->_error_page('4xx.html'), 'Allow', 'GET, HEAD');
    }

    if ($path eq '' || $path eq '/') {
        return $self->_response('200 OK', $self->_page('home'));
    }

    if ($path eq '/status' || $path eq '/status/') {
        my $body = $hx ? $self->_template('partials', 'status.html')
            : $self->_page('status');
        return $self->_response('200 OK', $body);
    }

    return $self->_response('404 Not Found', $self->_error_page('404.html'));
}

sub _template {
    my ($self, @parts) = @_;
    my $path = File::Spec->catfile($self->{root}, 'templates', @parts);
    return App::Files->read_bytes($path);
}

sub _error_page {
    my ($self, $name) = @_;
    my $path = File::Spec->catfile($self->{root}, 'public', 'errors', $name);
    return App::Files->read_bytes($path);
}

sub _page {
    my ($self, $page) = @_;

    # All names are selected by dispatch, never taken from user input.
    my $layout  = $self->_template('layouts', 'base.html');
    my $seo     = $self->_template('seo', "$page.html");
    my $content = $self->_template("$page.html");
    my $tailwind =
        $self->_template('partials', 'tailwind-' . $self->{asset_mode} . '.html');

    if ($page eq 'status') {
        my $fragment = $self->_template('partials', 'status.html');
        $content =~ s/<!-- STATUS -->/$fragment/ or die 'Status slot missing';
    }

    $layout =~ s/<!-- SEO -->/$seo/ or die 'SEO slot missing';
    $layout =~ s/<!-- TAILWIND -->/$tailwind/ or die 'CSS slot missing';
    $layout =~ s/<!-- CONTENT -->/$content/ or die 'Content slot missing';

    return $layout;
}

sub _response {
    my ($self, $status, $body, @extra) = @_;

    # Browser Tailwind inserts style elements. Static mode does not need this exception.
    my $style = $self->{asset_mode} eq 'cdn' ? "'self' 'unsafe-inline'" : "'self'";
    my $csp = "default-src 'self'; script-src 'self' https://cdn.jsdelivr.net; "
        . "style-src $style; img-src 'self'; font-src 'self'; connect-src 'self'; "
        . "object-src 'none'; base-uri 'none'; frame-ancestors 'none'; form-action 'self'";

    return {
        status  => $status,
        headers => [
            'Content-Type',            'text/html; charset=UTF-8',
            'Cache-Control',           'no-store',
            'Vary',                    'HX-Request',
            'Content-Security-Policy', $csp,
            'X-Content-Type-Options',  'nosniff',
            'Referrer-Policy',         'strict-origin-when-cross-origin',
            'X-Frame-Options',         'DENY',
            'X-Robots-Tag',            'noindex, nofollow',
            @extra,
        ],
        body => $body,
    };
}

sub failure {
    my ($class, $root) = @_;

    my $body = eval {
        App::Files->read_bytes(File::Spec->catfile($root, 'public', 'errors', '500.html'));
    };
    $body = '<!doctype html><html lang="en"><title>Service error</title>'
        . '<h1>Something went wrong</h1><p>Please try again later.</p></html>'
        unless defined $body && length $body;

    # This static recovery response needs neither configuration nor external script.
    my $self = bless { asset_mode => 'static' }, $class;
    return $self->_response('500 Internal Server Error', $body);
}

sub emit {
    my ($class, $response, $method, $handle) = @_;

    binmode $handle, ':raw' or die "Cannot set CGI output mode: $!";
    print {$handle} "Status: $response->{status}\r\n" or die 'Cannot write CGI status';
    my @headers = @{ $response->{headers} };
    while (@headers) {
        my ($name, $value) = splice @headers, 0, 2;
        print {$handle} "$name: $value\r\n" or die 'Cannot write CGI header';
    }
    print {$handle} "\r\n" or die 'Cannot write CGI header terminator';

    if (($method // '') ne 'HEAD') {
        print {$handle} $response->{body} or die 'Cannot write CGI body';
    }
    return;
}

1;

__END__

=head1 NAME

App::Web - small read-only CGI vertical slice

=head1 SYNOPSIS

    my $web = App::Web->new(root => $root, asset_mode => 'cdn');
    my $response = $web->dispatch({ method => 'GET', path => '/status' });
    App::Web->emit($response, 'GET', \*STDOUT);

=head1 CONTRACT

C<dispatch> accepts an explicit request hash and returns an HTTP response hash.
Only fixed GET/HEAD routes are supported. HTMX requests receive a trusted HTML
fragment; ordinary navigation receives a complete document. No request-supplied
value becomes a filesystem path or HTML. C<emit> writes headers once and
suppresses a HEAD response body. C<failure> uses a static error page.

The fixed layout slots compose trusted files only. Adopt the project's approved
escaping template engine before rendering dynamic values. Do not extend these
slots into an ad hoc template language.

=cut
