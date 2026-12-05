package App::RequestGuard;

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use constant MAX_BODY_BYTES  => 1_048_576;
use constant MAX_PATH_BYTES  => 2048;
use constant MAX_QUERY_BYTES => 4096;

# Validate raw CGI metadata without reading STDIN, decoding data or doing I/O.
# The absolute ceiling also applies to methods that this starter does not serve.
sub rejection ($class, $env, $method) {

    return '400 Bad Request' if length($method) > 32
        || $method !~ /\A[!#\$%&'*+\-.^_`|~0-9A-Za-z]+\z/;

    return '414 URI Too Long' if length($env->{PATH_INFO} // '') > MAX_PATH_BYTES
        || length($env->{QUERY_STRING} // '') > MAX_QUERY_BYTES;

    my $declared = $env->{CONTENT_LENGTH} // '';
    $declared = '0' if $declared eq '';

    return '400 Bad Request' if length($declared) > 20
        || $declared !~ /\A[0-9]+\z/;

    # Normalize leading zeroes and compare decimal strings before conversion.
    $declared =~ s/\A0+(?=[0-9])//;
    my $ceiling = '' . MAX_BODY_BYTES;
    return '413 Content Too Large' if length($declared) > length($ceiling)
        || (length($declared) == length($ceiling) && $declared gt $ceiling);

    return '405 Method Not Allowed' if $method ne 'GET' && $method ne 'HEAD';

    # The current two routes accept no body or content encoding other than identity.
    return '413 Content Too Large' if $declared ne '0';
    my $encoding = $env->{HTTP_CONTENT_ENCODING} // '';
    return '415 Unsupported Media Type' if length($encoding) > 32
        || ($encoding ne '' && lc($encoding) ne 'identity');

    return;
}

1;

__END__

=head1 NAME

App::RequestGuard - metadata-only admission policy for the read-only CGI starter

=head1 CONTRACT

C<rejection(\%env, $method)> returns a fixed CGI status string for rejection
or C<undef> for acceptance. It trusts the web server to validate HTTP framing
and expose byte CGI variables. This module does not read or drain STDIN.
The public application supports GET and HEAD only, with zero body bytes.
A future write route needs its own approved method, media and parser budgets.

=cut
