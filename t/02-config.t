use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use File::Temp qw(tempdir);
use File::Spec;
use App::Config;

my $root = tempdir(CLEANUP => 1);
mkdir File::Spec->catdir($root, 'conf') or die $!;
my $path = File::Spec->catfile($root, 'conf', 'app.json');

for my $case (
    ['{"asset_mode":"cdn"}', 1],
    ['{"asset_mode":"static"}', 1],
    ['{"asset_mode":"other"}', 0],
    ['{"asset_mode":[]}', 0],
    ['{}', 0],
    ['{"broken":', 0],
    ['[]', 0],
) {
    open my $file, '>:raw', $path or die $!;
    print {$file} $case->[0] or die $!;
    close $file or die $!;

    my $ok = eval { App::Config->load($root); 1 };
    is($ok ? 1 : 0, $case->[1], "configuration: $case->[0]");
}

unlink $path or die $!;
ok(!eval { App::Config->load($root); 1 }, 'missing configuration fails');

done_testing;
