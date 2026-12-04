#!/usr/bin/env perl

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
use FindBin;

# Use the application's private lib/ before any installed framework copy.
use lib "$FindBin::Bin/../lib";
use App;

# Home and environment are available before startup(). Mojito loads
# conf/<environment>.ini from the pinned home; no configuration values live
# in this CGI. Templates and storage never depend on CGI's CWD.
my $app = App->new( home => "$FindBin::Bin/..", environment => 'development', );
$app->run;
