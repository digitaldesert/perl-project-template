use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use FindBin;
use File::Temp qw(tempdir);

my $root = "$FindBin::Bin/..";
my $script = "$root/public/index.cgi";

# Each fixture uses a fresh CGI process and isolated byte metadata.
sub cgi ($request, @command) {
    local %ENV = %ENV;
    delete @ENV{qw(REQUEST_METHOD PATH_INFO QUERY_STRING CONTENT_LENGTH
        CONTENT_TYPE HTTP_CONTENT_ENCODING HTTP_HX_REQUEST)};
    @ENV{keys %{$request}} = values %{$request};

    open my $pipe, '-|', $^X, @command or die "Cannot start CGI: $!";
    binmode $pipe, ':raw' or die "Cannot set CGI capture mode: $!";
    local $/;
    my $response = <$pipe>;
    close $pipe or die 'CGI process failed';

    return $response;
}

my @cases = (
    ['GET without declared body', { REQUEST_METHOD => 'GET' }, 200],
    ['GET with explicit zero', { REQUEST_METHOD => 'GET', CONTENT_LENGTH => '0' }, 200],
    ['GET with padded zero', { REQUEST_METHOD => 'GET', CONTENT_LENGTH => '00000' }, 200],
    ['GET with forbidden body', { REQUEST_METHOD => 'GET', CONTENT_LENGTH => '1' }, 413],
    ['POST within ceiling', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => '4' }, 405],
    ['HTMX POST remains disabled', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => '4',
        PATH_INFO => '/status', HTTP_HX_REQUEST => 'true' }, 405],
    ['POST at ceiling', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => '1048576' }, 405],
    ['POST over ceiling', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => '1048577' }, 413],
    ['POST length with whitespace', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => ' 1' }, 400],
    ['invalid content length', { REQUEST_METHOD => 'GET', CONTENT_LENGTH => 'invalid' }, 400],
    ['up to 20 numeric digits stay bounded', { REQUEST_METHOD => 'POST',
        CONTENT_LENGTH => '9' x 20 }, 413],
    ['oversized length metadata', { REQUEST_METHOD => 'POST', CONTENT_LENGTH => '0' x 21 }, 400],
    ['method syntax', { REQUEST_METHOD => 'G ET' }, 400],
    ['unknown well-formed method', { REQUEST_METHOD => 'OPTIONS' }, 405],
    ['unknown route at path limit', { PATH_INFO => '/' . ('a' x 2047) }, 404],
    ['path over limit', { PATH_INFO => '/' . ('a' x 2048) }, 414],
    ['query at limit', { QUERY_STRING => 'a' x 4096 }, 200],
    ['query over limit', { QUERY_STRING => 'a' x 4097 }, 414],
    ['identity content encoding', { HTTP_CONTENT_ENCODING => 'Identity' }, 200],
    ['unsupported content encoding', { HTTP_CONTENT_ENCODING => 'gzip' }, 415],
);

for my $case (@cases) {
    my ($label, $request, $code) = @{$case};
    like(cgi($request, $script), qr/\AStatus: $code /, $label);
}

my $no_config = tempdir(CLEANUP => 1);
my @bootstrap = ("-I$root/lib", '-MApp', '-e',
    'App->new(home => shift)->run', $no_config);
like(cgi({REQUEST_METHOD => 'POST'}, @bootstrap),
    qr/\AStatus: 405 [^\r\n]+\r\n.*\r\nAllow: GET, HEAD\r\n/s,
    'method rejected without configuration or templates, with Allow');
my $head = cgi({REQUEST_METHOD => 'HEAD', CONTENT_LENGTH => '1'}, @bootstrap);
like($head, qr/\AStatus: 413 /, 'HEAD body rejected without configuration or templates');
like($head, qr/\r\n\r\n\z/, 'rejected HEAD emits no response body');
like(cgi({REQUEST_METHOD => 'GET', HTTP_HX_REQUEST => 'true',
    PATH_INFO => '/status'}, $script),
    qr/\AStatus: 200 .*\r\n\r\n<p class=/s, 'normal HTMX fragment preserved');

done_testing;
