package App::Files;

use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

# Read a trusted, small project file as bytes; throw on I/O failure.
sub read_bytes ($class, $path) {

    open my $handle, '<:raw', $path or die "Cannot read required project file: $!";
    local $/;
    my $content = <$handle>;
    close $handle or die "Cannot close required project file: $!";

    return defined $content ? $content : '';
}

1;

__END__

=head1 NAME

App::Files - bounded-purpose reader for trusted project files

=head1 SYNOPSIS

    my $bytes = App::Files->read_bytes($trusted_path);

=head1 DESCRIPTION

Reads a trusted configuration or template file as bytes. Callers select fixed
project paths, never request-controlled filenames. Throws on I/O failure.
This small core-only bootstrap adapter can be replaced with Path::Tiny without
changing callers.

=cut
