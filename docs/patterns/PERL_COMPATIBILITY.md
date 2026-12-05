# Perl 5.26.3 language and dependency boundaries

CORE. The minimum version is a deployment constraint, not a reason to write
Perl 5.8 style code or to assume that the old interpreter is security-maintained.
Use the approved project preamble; the examples here follow the project's
signature and switch convention. Verify against root standards before adoption.

```perl
use 5.26.3;
no feature 'switch';
use warnings;
use feature 'signatures';
no warnings 'experimental::signatures';
```

`use 5.26.3` enforces a minimum version, enables the 5.26 feature bundle and
lexically enables strictness. It does not enable warnings or signatures.
The switch feature is included in that bundle; disabling it is a local
policy. Suppression is limited to experimental signatures, which were not
stable until 5.36. A version declaration in one file does not set the lexical
features of another file. Do not assume a newer host runs with its newest
feature bundle when a module explicitly declares 5.26.3.

| Feature | Target decision |
| --- | --- |
| Lexical variables, three-argument open, lexical handles, `//`, `state`, `say` | Available; use when clear; state is persistent within a process |
| Postfix dereferencing (`$ref->@*`) | Available and nonexperimental in 5.26; examples retain project brace style |
| `fc`, `\A`, `\z`, `qr//`, hash/array slices | Available; Unicode and aliasing contracts still apply |
| Positional signatures, defaults and final slurpy array/hash | Available, experimental; use approved preamble and test on target |
| `given/when`, smartmatch | Avoid by project policy; not a modern replacement for explicit dispatch |
| `try/catch`, builtin namespace, `class/field/method`, `isa` operator | Do not use newer features |
| Named signature parameters or signature syntax copied from newer Perl | Do not assume supported; use positional or explicit option pairs |

When changing legacy functions check context, aliasing, arity, defaults,
prototype behavior and special callbacks before converting to signatures.
Never suppress broad warnings to make conversion compile.

## Dependency decision

1. Reuse the project's existing capability and supported module versions.
2. Choose a core builtin or core module when it meets the contract clearly.
3. Check the exact 5.26.3 core distribution with `Module::CoreList` on a
   development system, or the versioned core module list; do not infer core
   status from the installed `@INC`. Core availability does not prove that a
   shared-host build includes a usable compiled component.
4. For non-core modules, record distribution/version, minimum Perl version,
   transitive dependencies, XS/ABI/native libraries, installation privileges,
   security maintenance and actual shared-host availability. Avoid redundant
   modules and imports; prefer `use Module ();` if no import is required.
5. Compare fresh CGI startup and runtime if performance motivated the choice.
   Do not replace approved parsing, cryptography or security libraries with
   hand-written approximations to remove a dependency.

Verify the CGI interpreter (including hosting-specific shebang), module search
path, architecture, loaded module versions and the exact target test suite.
A supported modern interpreter is preferable where deployment permits it;
maintain compatibility without claiming that upstream 5.26.3 is secure today.

## Reading and authority

[MP] language and idioms; [PBP] modules and standards; [LP] fundamentals.
Target authority: [feature](https://perldoc.perl.org/5.26.3/feature),
[perlsub](https://perldoc.perl.org/5.26.3/perlsub),
[perl5260delta](https://perldoc.perl.org/5.26.3/perl5260delta),
[perlmodlib](https://perldoc.perl.org/5.26.3/perlmodlib).
See [REFERENCES](REFERENCES.md).
