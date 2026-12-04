#!/usr/bin/env perl

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use FindBin;
use File::Find qw(find);

chdir "$FindBin::Bin/.." or die "Cannot enter project root: $!";

my @sources;
find(
    {
        no_chdir => 1,
        # File::Find localizes $_; ignore possible callback arguments.
        wanted => sub (@) {
            my $path = $File::Find::name;
            if (-d $path && ($path =~ m{\Alib/Mojito[^/]*(?:/|\z)}
                    || $path =~ m{(?:\A|/)(?:vendor|generated|fixtures)(?:/|\z)}
                    || $path eq 'public/assets')) {
                $File::Find::prune = 1;
                return;
            }
            return unless -f $path && !-l $path;
            return if $path =~ m{\Alib/Mojito[^/]*(?:/|\z)};

            if ($path =~ /\.(?:pm|pl|plx|cgi|t)\z/) {
                push @sources, $path;
                return;
            }

            # Identify extensionless Perl tools by shebang, never execute
            # unknown files to determine their language.
            return unless $path =~ m{\Ascript/} && $path !~ m{(?:\A|/)[^/]*\.};
            open my $handle, '<:raw', $path or die "Cannot read $path: $!";
            my $line = <$handle> // '';
            close $handle or die "Cannot close $path: $!";
            push @sources, $path
                if $line =~ m{\A\#!\s*(?:/\S*/env\s+(?:-S\s+)?)?(?:/\S*/)?perl(?:ml)?(?:\s|\z)};
        },
    },
    qw(lib public script t),
);

# Compile only the trusted, classified checkout. BEGIN/use execute at compile time.
for my $file (sort @sources) {
    system($^X, '-Ilib', '-c', $file) == 0
        or die "Compilation failed: $file\n";
}

my $runner = 'my $app = App::Prove->new; '
    . '$app->process_args(qw(-lr t)); exit($app->run ? 0 : 1)';
system($^X, '-MApp::Prove', '-e', $runner) == 0
    or die "Test suite failed\n";

print "Perl compilation and tests passed\n";
