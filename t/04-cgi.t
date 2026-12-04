use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use FindBin;

my $script = "$FindBin::Bin/../public/index.cgi";

# Execute a fresh CGI process with isolated request headers and collect its output.
sub request ($method, $path, $hx) {

    local $ENV{REQUEST_METHOD} = $method;
    local $ENV{PATH_INFO} = $path;
    local $ENV{HTTP_HX_REQUEST} = $hx;

    open my $pipe, '-|', $^X, $script or die $!;
    binmode $pipe, ':raw' or die $!;
    local $/;
    my $result = <$pipe>;
    close $pipe or die 'CGI process failed';

    return $result;
}

my $home = request('GET', '/', '');
like($home, qr/\AStatus: 200 OK\r\n/, 'home CGI response');
like($home, qr/\r\n\r\n<!doctype html>/, 'headers separated from HTML');
like($home, qr/Perl application is running/, 'home content');

my $status = request('GET', '/status', 'true');
like($status, qr/\AStatus: 200 OK/, 'HTMX CGI response');
like($status, qr/\r\n\r\n<p class=/, 'fragment body');

like(request('GET', '/not-found', ''), qr/\AStatus: 404 Not Found/, '404 response');
like(request('POST', '/', ''), qr/\AStatus: 405 Method Not Allowed/, '405 response');
like(request('HEAD', '/', ''), qr/\r\n\r\n\z/, 'HEAD has no content');

done_testing;
