use 5.26.3;
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';

use Test::More;
use FindBin;
use File::Spec;
use App;
use App::Files;

my $root = "$FindBin::Bin/..";
my $preamble = qr/use 5\.26\.3;\nuse warnings;\nuse feature 'signatures';\nno warnings 'experimental::signatures';/;

# Read a trusted starter fixture by explicit repository-relative path.
sub read_project ($relative) {
    return App::Files->read_bytes(File::Spec->catfile($root, $relative));
}

my @modules = qw(lib/App.pm lib/App/Config.pm lib/App/Files.pm lib/App/RequestGuard.pm lib/App/Web.pm);
for my $module (@modules) {
    my $source = read_project($module);
    my $package = $module;
    $package =~ s{\Alib/|\.pm\z}{}g;
    $package =~ s{/}{::}g;

    like($source, qr/\Apackage \Q$package\E;/, "$module declares exact-case package");
    like($source, $preamble, "$module required Perl preamble");
    like($source, qr/\n1;\n/, "$module true module return");
}

for my $file (qw(public/index.cgi script/verify.pl t/00-load.t t/01-web.t
    t/02-config.t t/03-public.t t/04-cgi.t t/05-conventions.t t/06-request-admission.t)) {
    like(read_project($file), $preamble, "$file required Perl preamble");
}

ok(!-e "$root/assets", 'no separate root assets directory');
ok(!-e "$root/public/assets/css/theme.css", 'theme tokens consolidated into app.css');
ok(-s "$root/script/tailwind.css", 'private standalone compiler input exists');
ok(-x "$root/public/index.cgi", 'CGI executable');
ok(-x "$root/script/verify.pl", 'verification script executable');
ok(-x "$root/script/build-css", 'optional compiler script executable');
like(read_project('public/assets/css/app.css'), qr/--app-surface:/, 'local theme token');
like(read_project('public/assets/css/app.css'), qr/\.error-page\s*\{/, 'error base styles');

my $layout = read_project('templates/layouts/base.html');
like($layout, qr{href="/icon\.svg"}, 'layout refers to supplied icon');
unlike($layout, qr{/assets/css/theme\.css}, 'layout has no missing stylesheet');
like(read_project('script/build-css'), qr{-i script/tailwind\.css}, 'compiler input path');
like(read_project('opencode.json'), qr{perl script/verify\.pl}, 'OpenCode verify command');
like(read_project('public/.htaccess'), qr/^DirectoryIndex index\.cgi$/m, 'CGI directory index');
like(read_project('public/.htaccess'), qr/^AcceptPathInfo On$/m, 'CGI path info enabled');

ok(App->new(home => $root, environment => 'development'), 'bootstrap constructor');
ok(!eval { App->new(home => $root, environment => 'unknown'); 1 },
    'reject unsupported environment label');

done_testing;
