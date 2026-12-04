#!/usr/bin/env perl

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use FindBin;

# Use the application's private lib/ before other installed modules.
use lib "$FindBin::Bin/../lib";
use App;

# Pin the project home and environment explicitly. The core-only starter
# loads conf/app.json from this home; a derived framework may define an
# environment-specific configuration contract. Never depend on CGI's CWD.
my $app = App->new( home => "$FindBin::Bin/..", environment => 'development', );
$app->run;
