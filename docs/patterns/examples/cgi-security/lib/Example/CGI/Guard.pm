package Example::CGI::Guard;

use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
use Errno qw(EINTR);

# The route policy is trusted application configuration, never request data.
# This small-buffer example is not an upload or general media parser.
sub check ($env, $policy) {
    my $limit = $policy->{max_body};
    die 'Invalid trusted body budget'
        unless defined $limit && $limit =~ /\A[0-9]{1,7}\z/
        && $limit <= 1_048_576;

    my $method = $env->{REQUEST_METHOD} // '';
    return { status => 400 } unless length($method) <= 32
        && $method =~ /\A[!#\$%&'*+\-.^_`|~0-9A-Za-z]+\z/;
    return { status => 405, allow => join(', ', @{ $policy->{methods} }) }
        unless grep { $_ eq $method } @{ $policy->{methods} };

    # CGI metadata is expected to be raw bytes, not decoded characters.
    for my $pair (['QUERY_STRING', 4096], ['PATH_INFO', 2048]) {
        my ($key, $max) = @{$pair};
        return { status => 414 } if length($env->{$key} // '') > $max;
    }

    my $raw = $env->{CONTENT_LENGTH};
    if (!defined $raw || $raw eq '') {
        return { status => 411 } if $policy->{require_length};
        $raw = '0';
    }
    # Check grammar before conversion; metadata budget also bounds zero padding.
    return { status => 400 } if length($raw) > 20
        || $raw !~ /\A[0-9]+\z/;
    $raw =~ s/\A0+(?=[0-9])//;
    my $ceiling = "$limit";
    return { status => 413 } if length($raw) > length($ceiling)
        || (length($raw) == length($ceiling) && $raw gt $ceiling);
    my $length = 0 + $raw;

    my $encoding = $env->{HTTP_CONTENT_ENCODING} // '';
    return { status => 415 } if length($encoding) > 32
        || ($encoding ne '' && lc($encoding) ne 'identity');

    # Exact allowlist for this example; intentionally rejects parameters.
    # A production parser must separately validate media parameters/charset.
    if ($length > 0 || $policy->{require_length}) {
        my $type = $env->{CONTENT_TYPE} // '';
        return { status => 415 } if length($type) > 128
            || !grep { lc($type) eq $_ } @{ $policy->{media} // [] };
    }
    return { status => 200, length => $length };
}

# Call only after a successful preflight, before any parser or business action.
# Never read beyond CONTENT_LENGTH. Caller supplies a raw, blocking handle.
# Provider read deadlines are essential: this function is not a slow-client guard.
sub read_body ($fh, $length) {
    die 'Invalid trusted read length' unless defined $length
        && $length =~ /\A[0-9]{1,7}\z/ && $length <= 1_048_576;
    my $body = '';
    my $remaining = $length;
    while ($remaining > 0) {
        my $chunk = '';
        my $wanted = $remaining > 8192 ? 8192 : $remaining;
        my $n = read($fh, $chunk, $wanted);
        if (!defined $n) {
            next if $! == EINTR;
            return { status => 500 };
        }
        return { status => 400 } if $n == 0;
        $body .= $chunk;
        $remaining -= $n;
    }
    return { status => 200, body => $body };
}

1;
