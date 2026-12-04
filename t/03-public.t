use 5.026003;
use strict;
use warnings;

use Test::More;
use FindBin;

my $root = "$FindBin::Bin/..";
for my $file (qw(
    .htaccess index.cgi robots.txt humans.txt favicon.ico favicon.svg
    errors/4xx.html errors/404.html errors/5xx.html errors/500.html
    assets/css/theme.css assets/css/app.css assets/js/app.js
)) {
    ok(-s "$root/public/$file", "public/$file exists and is nonempty");
}
for my $private (qw(conf lib database templates scripts t .git)) {
    ok(!-e "$root/public/$private", "private $private not in document root");
}

done_testing;
