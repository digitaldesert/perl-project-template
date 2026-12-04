use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use FindBin;
use App::Config;
use App::Web;

my $root = "$FindBin::Bin/..";
my $config = App::Config->load($root);
ok($config->{asset_mode} eq 'cdn' || $config->{asset_mode} eq 'static',
    'configuration loads');

my $web = App::Web->new(root => $root, asset_mode => 'cdn');
my $home = $web->dispatch({method => 'GET', path => '/'});
is($home->{status}, '200 OK', 'home status');
like($home->{body}, qr/<!doctype html>/, 'full HTML');
like($home->{body}, qr/hx-get="\/status"/, 'HTMX enhancement');
like($home->{body}, qr/href="\/status"/, 'ordinary link fallback');
like($home->{body}, qr/\@tailwindcss\/browser\@4\.3\.0/, 'Tailwind CDN pinned');
like($home->{body}, qr/htmx\.org\@2\.0\.11/, 'HTMX pinned');
unlike($home->{body}, qr/<!-- (?:SEO|CONTENT|TAILWIND) -->/, 'all layout slots filled');

my $full = $web->dispatch({method => 'GET', path => '/status'});
my $part = $web->dispatch({method => 'GET', path => '/status', hx_request => 'true'});
is($part->{status}, '200 OK', 'fragment status');
like($full->{body}, qr/<!doctype html>/, 'ordinary status page');
unlike($part->{body}, qr/<html/i, 'HTMX status is fragment');
like($full->{body}, qr/\Q$part->{body}\E/, 'same partial used for both responses');
my %headers = @{ $part->{headers} };
is($headers{Vary}, 'HX-Request', 'fragment cache varies');
is($headers{'Cache-Control'}, 'no-store', 'no stale HTMX cache');
like($headers{'Content-Security-Policy'}, qr/script-src 'self' https:\/\/cdn\.jsdelivr\.net;/,
    'scripts restricted to same origin and CDN');
unlike($headers{'Content-Security-Policy'}, qr/unsafe-eval/, 'no unsafe eval');
is($headers{'X-Robots-Tag'}, 'noindex, nofollow', 'starter not indexable');

my $static = App::Web->new(root => $root, asset_mode => 'static');
my $static_home = $static->dispatch({method => 'GET', path => '/'});
like($static_home->{body}, qr{/assets/css/tailwind\.css}, 'static CSS reference');
unlike($static_home->{body}, qr/\@tailwindcss\/browser/, 'no browser compiler in static mode');
my %static_headers = @{ $static_home->{headers} };
unlike($static_headers{'Content-Security-Policy'}, qr/unsafe-inline/, 'static mode tighter CSP');

my $not_found = $web->dispatch({method => 'GET', path => '/../../conf/app.json'});
is($not_found->{status}, '404 Not Found', 'unrecognized path rejected');
unlike($not_found->{body}, qr/asset_mode/, 'no configuration disclosure');

my $forbidden = $web->dispatch({method => 'POST', path => '/'});
is($forbidden->{status}, '405 Method Not Allowed', 'write method rejected');
my %method_headers = @{ $forbidden->{headers} };
is($method_headers{Allow}, 'GET, HEAD', 'Allow header');

my $head = $web->dispatch({method => 'HEAD', path => '/'});
my $output = '';
open my $stream, '>', \$output or die $!;
App::Web->emit($head, 'HEAD', $stream);
close $stream or die $!;
like($output, qr/\AStatus: 200 OK\r\n/, 'CGI status header');
like($output, qr/\r\n\r\n\z/, 'HEAD has no body');

my $error = App::Web->failure($root);
is($error->{status}, '500 Internal Server Error', 'generic server error');
like($error->{body}, qr/Something went wrong/, 'static 500 page');

done_testing;
