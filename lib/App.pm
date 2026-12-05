package App;

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use App::RequestGuard;
use App::Web;

# Construct the core-only CGI application using an explicit project home.
# Environment is recorded for the caller; no environment-specific config
# or browser diagnostics are implied by this starter.
sub new ($class, %args) {
    die 'Project home required' unless defined $args{home} && length $args{home};
    my $environment = $args{environment} // 'development';
    die 'Invalid application environment'
        unless $environment eq 'development' || $environment eq 'production';

    return bless {
        home        => $args{home},
        environment => $environment,
    }, $class;
}

# Handle one fresh-process CGI request and emit one authoritative response.
# Configuration/dispatch failures are logged without sensitive details.
sub run ($self) {
    my $method = $ENV{REQUEST_METHOD} // 'GET';

    if (my $status = App::RequestGuard->rejection(\%ENV, $method)) {
        App::Web->emit(App::Web->rejected($status), $method, \*STDOUT);
        return;
    }

    my $response = eval {
        require App::Config;
        my $config = App::Config->load($self->{home});
        my $web = App::Web->new(
            root       => $self->{home},
            asset_mode => $config->{asset_mode},
        );

        $web->dispatch({
            method     => $method,
            path       => $ENV{PATH_INFO} // '',
            hx_request => $ENV{HTTP_HX_REQUEST} // '',
        });
    };

    if (!$response) {
        warn "Application dispatch failed\n";
        $response = App::Web->failure($self->{home});
    }

    App::Web->emit($response, $method, \*STDOUT);
    return;
}

1;

__END__

=head1 NAME

App - minimal first-party CGI lifecycle adapter

=head1 SYNOPSIS

    my $app = App->new(home => $root, environment => 'development');
    $app->run;

=head1 CONTRACT

C<new> requires a trusted project home. The environment is a validated label;
the starter uses C<conf/app.json> in both modes and never displays diagnostic
exceptions. C<run> handles one CGI request, delegating configuration, dispatch
and response emission to the existing first-party modules. This is not a
Mojito implementation; adopt a real framework only by explicit project choice.

=cut
