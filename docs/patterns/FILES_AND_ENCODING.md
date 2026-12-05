# Files, encoding and bounded I/O

CORE. `App::Files->read_bytes` is for small trusted project files only. Never
use it to slurp uploads or arbitrary user-selected files. Keep private data
outside public/. Use checked three-argument open, lexical handles and explicit
byte/character boundaries. Reuse an approved Path::Tiny helper if one exists.

Standalone `lib/App/Pattern/Files.pm`: bounded UTF-8 read for an application-
selected trusted regular file, not an upload endpoint or path security layer.

```perl standalone
package App::Pattern::Files;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Encode qw(decode FB_CROAK);

# Read at most 64 KiB of a trusted file and decode strict UTF-8 once.
# Throw on oversized input, malformed encoding or I/O error.
sub read_text ($path) {
    open my $handle, '<:raw', $path or die 'Cannot open required file';
    my $bytes = '';
    my $limit = 65536;

    while (1) {
        my $chunk = '';
        my $remaining = $limit - length($bytes);
        my $want = $remaining < 8192 ? $remaining + 1 : 8192;
        my $count = read $handle, $chunk, $want;
        die 'Cannot read required file' unless defined $count;
        last unless $count;
        die 'File exceeds size limit' if length($bytes) + $count > $limit;
        $bytes .= $chunk;
    }
    close $handle or die 'Cannot close required file';

    return decode('UTF-8', $bytes, FB_CROAK);
}

1;

__END__

=head1 NAME

App::Pattern::Files - bounded trusted UTF-8 file reading example

=head1 CONTRACT

C<read_text> accepts a trusted regular file path and returns decoded text.
The caller owns path safety and file lifecycle. Not suitable for streams that
can block indefinitely, user-controlled paths, or arbitrary uploads.

=cut
```

Decode bytes once at input and encode once at output. `App::Web->emit` writes
raw bytes; a future dynamic renderer must provide correctly encoded response
bytes at that boundary. Do not double encode a renderer's byte output.

For large input, stream through an approved parser with byte/record limits;
CSV requires quoted-field and multiline handling, not `split /,/`. For private
writes use a reviewed atomic replacement strategy where needed (temporary file
in the same directory, checked close/rename, permissions and durability policy).
For subprocesses use list-form `system`, inspect launch failure, signal and
exit status; never interpolate untrusted data into shell commands.

## I/O details that matter in CGI

The bounded reader consumes at most one byte past the limit to distinguish an
exact-size file from oversized input. Never rely on `-s` alone: file size can
change and streams may report zero. This trusted-file example intentionally
leaves symlink, race and authorization handling to its caller. For untrusted
paths prefer server-owned identifiers and private directories; a prefix check
or `-f` alone is not a race-free confinement mechanism.

Use `Encode` strict `UTF-8` decoding (not permissive `utf8`) for external bytes.
`use utf8` changes source interpretation, not CGI I/O. Specify input and output
encodings independently, including DB driver and renderer behavior; avoid
mixing `:encoding(UTF-8)` with a second manual decode. Use `FB_CROAK` and a local
buffer because checked Encode calls may modify their source scalar. Do not
assume byte length equals character count. For raw HTTP output encode first,
then compute byte lengths. Do not set global I/O layers casually.

For line processing use `while (defined(my $line = <$fh>))` on a trusted bounded
stream; line iteration is not a memory cap for adversarial giant lines. Prefer
record-aware streaming parsers. For atomic replacement, create a unique file
with restrictive permissions in the destination directory, check writes and
close, then rename. Atomic visibility is not crash durability; locking,
filesystem semantics and fsync policy require separate design. Never use a
predictable temporary name or `open` in two-argument form on external data.

**Verify:** malformed UTF-8, empty file, exact size boundary, oversized file,
missing file, permission failure, Unicode round trip and path trust assumptions.

## Reading and authority

[PC] files and I/O recipes; [PBP] chapter 10; [LP] filehandles and input/output. Runtime: [open](https://perldoc.perl.org/5.26.3/functions/open), [read](https://perldoc.perl.org/5.26.3/functions/read), [Encode](https://perldoc.perl.org/5.26.3/Encode), [perlunicode](https://perldoc.perl.org/5.26.3/perlunicode). See [REFERENCES](REFERENCES.md) for editions, scope and source links.
