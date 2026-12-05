use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
use Test::More;
use Example::CGI::Guard ();

my $policy = { methods => ['POST'], max_body => 65536, require_length => 1,
    media => ['application/x-www-form-urlencoded'] };
my %base = (REQUEST_METHOD => 'POST', CONTENT_LENGTH => '3',
    CONTENT_TYPE => 'application/x-www-form-urlencoded');
sub result ($changes, $expected, $name) {
    my $r = Example::CGI::Guard::check({%base, %{$changes}}, $policy);
    is($r->{status}, $expected, $name);
    return $r;
}
is(result({}, 200, 'valid form')->{length}, 3, 'length parsed');
for my $case (
    ['0', 200], ['65536', 200], ['65537', 413], ['00065536', 200],
    ['99999999999999999999', 413], ['999999999999999999999', 400],
    ['-1', 400], ['+1', 400], [' 1', 400], ['1 ', 400], ['1.0', 400],
    ['1e4', 400], ['1,2', 400], ["1\n", 400], ["\x{0661}", 400],
    ['', 411], [undef, 411]) {
    result({CONTENT_LENGTH => $case->[0]}, $case->[1], 'length boundary');
}
is(result({REQUEST_METHOD => 'GET'}, 405, 'method mismatch')->{allow}, 'POST', 'Allow');
result({REQUEST_METHOD => "POST\n"}, 400, 'malformed method');
result({REQUEST_METHOD => 'A' x 33}, 400, 'long method');
result({CONTENT_TYPE => 'application/json'}, 415, 'wrong media');
result({CONTENT_TYPE => 'APPLICATION/X-WWW-FORM-URLENCODED'}, 200, 'media case');
result({CONTENT_TYPE => ''}, 415, 'missing media');
result({CONTENT_TYPE => 'a' x 129}, 415, 'long media');
result({HTTP_CONTENT_ENCODING => 'gzip'}, 415, 'compressed disabled');
result({HTTP_CONTENT_ENCODING => 'identity'}, 200, 'identity');
result({QUERY_STRING => 'x' x 4096}, 200, 'query boundary');
result({QUERY_STRING => 'x' x 4097}, 414, 'query overflow');
result({PATH_INFO => 'x' x 2049}, 414, 'path overflow');
my $get = {methods => ['GET','HEAD'], max_body => 0};
for my $method ('GET', 'HEAD') {
    is(Example::CGI::Guard::check({REQUEST_METHOD=>$method}, $get)->{status}, 200, 'bodyless');
    is(Example::CGI::Guard::check({REQUEST_METHOD=>$method,CONTENT_LENGTH=>1}, $get)->{status}, 413, 'body forbidden');
}
my $bytes = 'abcEXTRA';
open my $fh, '<:raw', \$bytes or die $!;
is_deeply(Example::CGI::Guard::read_body($fh, 3), {status=>200,body=>'abc'}, 'exact body');
is(tell($fh), 3, 'extra bytes not read');
is_deeply(Example::CGI::Guard::read_body($fh, 0), {status=>200,body=>''}, 'zero no read');
is(tell($fh), 3, 'zero preserved offset');
is(Example::CGI::Guard::read_body($fh, 6)->{status}, 400, 'truncated');
my $large = 'z' x 16385;
open my $large_fh, '<:raw', \$large or die $!;
is(Example::CGI::Guard::read_body($large_fh, length($large))->{body}, $large, 'multi chunk');
my $binary = "\x00\xff\x80";
open my $binary_fh, '<:raw', \$binary or die $!;
is(Example::CGI::Guard::read_body($binary_fh, 3)->{body}, $binary, 'raw bytes');
my $ok = eval { Example::CGI::Guard::read_body($fh, 1_048_577); 1 };
ok(!$ok, 'invalid trusted read budget rejected');
done_testing();
