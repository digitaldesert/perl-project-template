requires 'perl', '5.026003';

# Core-only runtime. Add external dependencies only by architectural decision.
on 'develop' => sub {
    requires 'Perl::Tidy';
    requires 'Perl::Critic';
};
