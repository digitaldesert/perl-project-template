use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
use Test::More;

use_ok('App');
use_ok('App::Files');
use_ok('App::Config');
use_ok('App::Web');

done_testing;
