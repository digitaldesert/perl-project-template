package App::Config;

use 5.026003;
use strict;
use warnings;

use File::Spec;
use JSON::PP qw(decode_json);
use App::Files;

sub load {
    my ($class, $root) = @_;

    my $path = File::Spec->catfile($root, 'conf', 'app.json');
    my $data = decode_json(App::Files->read_bytes($path));

    die 'Invalid application configuration' unless ref $data eq 'HASH';
    my $mode = $data->{asset_mode};
    die 'Invalid asset_mode' unless defined $mode && !ref $mode
        && ($mode eq 'cdn' || $mode eq 'static');

    return { asset_mode => $mode };
}

1;

__END__

=head1 NAME

App::Config - validate the starter application's configuration

=head1 SYNOPSIS

    my $config = App::Config->load($project_root);

=head1 DESCRIPTION

Reads the tracked JSON configuration once per CGI invocation. Returns a new
hash reference containing the validated asset mode. Missing or malformed
configuration throws; the entrypoint handles failures without revealing details.

=cut
