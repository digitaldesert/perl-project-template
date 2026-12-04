#!/usr/bin/env perl

use 5.026003;
use strict;
use warnings;

use FindBin;
use File::Find qw(find);

chdir "$FindBin::Bin/.." or die "Cannot enter project root: $!";

my @sources;
find(
    {
        no_chdir => 1,
        wanted   => sub {
            push @sources, $File::Find::name
                if -f $_ && /\.(?:pm|pl|cgi|t)\z/;
        },
    },
    'lib', 'public', 'scripts', 't',
);

for my $file (sort @sources) {
    system($^X, '-Ilib', '-c', $file) == 0
        or die "Compilation failed: $file\n";
}

my $runner = 'my $app = App::Prove->new; '
    . '$app->process_args(qw(-lr t)); exit($app->run ? 0 : 1)';
system($^X, '-MApp::Prove', '-e', $runner) == 0
    or die "Test suite failed\n";

print "Perl compilation and tests passed\n";
