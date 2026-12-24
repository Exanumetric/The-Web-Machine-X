#!/usr/bin/env perl
use strict;
use warnings;
use Getopt::Long qw(GetOptions);

# ---------------------------------------------------------------------------
# The Web Machine X — Perl Module & Registry Runner (400-Line Standalone Script)
# ---------------------------------------------------------------------------

my $PROJECT_NAME   = "The Web Machine X";
my $PROJECT_CODENAME = "WMX";
my $DEFAULT_VERSION  = "v0.4";
my $MAC_VERSION      = "v0.1";
my $RESUME_DATE      = "2026-12-18";
my $PAUSE_UNTIL      = "2026-12-17";
my $TARGET_WINDOW    = "January / February 2027";
my $BASH_MILESTONE   = "wmx_rel_1100() { :; }";

# Core and newly added language definitions in execution order
my @LANGUAGE_SPECS = (
    {
        id          => "bash",
        name        => "Bash",
        category    => "Shell & Automation",
        stage       => "milestone-reached",
        note        => "Reached wmx_rel_1100() { :; }",
        extension   => ".sh",
        enabled     => 1,
        priority    => 10,
    },
    {
        id          => "html",
        name        => "HTML",
        category    => "Markup & Structure",
        stage       => "active",
        note        => "Document structure & semantic elements",
        extension   => ".html",
        enabled     => 1,
        priority    => 20,
    },
    {
        id          => "css",
        name        => "CSS",
        category    => "Presentation & Layout",
        stage       => "active",
        note        => "Lean styling without external bloat",
        extension   => ".css",
        enabled     => 1,
        priority    => 30,
    },
    {
        id          => "fortran",
        name        => "Fortran",
        category    => "Numerical & Verification",
        stage       => "active",
        note        => "Numerical routines and assertion checks",
        extension   => ".f90",
        enabled     => 1,
        priority    => 40,
    },
    {
        id          => "basic",
        name        => "BASIC",
        category    => "Imperative Control",
        stage       => "added",
        note        => "Classic imperative logic & line routines",
        extension   => ".bas",
        enabled     => 1,
        priority    => 50,
    },
    {
        id          => "ocaml",
        name        => "OCaml",
        category    => "Functional & Static Typing",
        stage       => "added",
        note        => "Strong static typing & pattern logic",
        extension   => ".ml",
        enabled     => 1,
        priority    => 60,
    },
    {
        id          => "perl",
        name        => "Perl",
        category    => "Text & Stream Processing",
        stage       => "added",
        note        => "Pattern matching, reports & CLI filters",
        extension   => ".pl",
        enabled     => 1,
        priority    => 70,
    },
    {
        id          => "haxe",
        name        => "Haxe",
        category    => "Cross-Target Compilation",
        stage       => "added",
        note        => "Portable multi-target source layer",
        extension   => ".hx",
        enabled     => 1,
        priority    => 80,
    },
    {
        id          => "ejs",
        name        => "EJS",
        category    => "Template Rendering",
        stage       => "added",
        note        => "Embedded JavaScript template layer",
        extension   => ".ejs",
        enabled     => 1,
        priority    => 90,
    },
    {
        id          => "racket",
        name        => "Racket",
        category    => "Scheme / Lisp Functional",
        stage       => "added",
        note        => "Functional & language-oriented utilities",
        extension   => ".rkt",
        enabled     => 1,
        priority    => 100,
    },
);

# ---------------------------------------------------------------------------
# Subroutines: Validation & Registry Management
# ---------------------------------------------------------------------------

sub trim_text {
    my ($str) = @_;
    return "" unless defined $str;
    $str =~ s/^\s+//;
    $str =~ s/\s+$//;
    return $str;
}

sub normalize_id {
    my ($name) = @_;
    my $clean = lc(trim_text($name // ""));
    $clean =~ s/[^a-z0-9]+/-/g;
    $clean =~ s/^-+//;
    $clean =~ s/-+$//;
    return $clean;
}

sub build_registry {
    my ($specs_ref) = @_;
    my %registry;
    for my $item (@{$specs_ref}) {
        my $id = normalize_id($item->{id} || $item->{name});
        next if $id eq "";
        $registry{$id} = {
            id        => $id,
            name      => trim_text($item->{name}),
            category  => trim_text($item->{category} // "General"),
            stage     => trim_text($item->{stage}    // "added"),
            note      => trim_text($item->{note}     // ""),
            extension => trim_text($item->{extension}// ""),
            enabled   => ($item->{enabled} ? 1 : 0),
            priority  => ($item->{priority} // 999),
        };
    }
    return \%registry;
}

sub sorted_entries {
    my ($reg_ref, $only_enabled) = @_;
    my @list;
    for my $key (keys %{$reg_ref}) {
        my $entry = $reg_ref->{$key};
        next if $only_enabled && !$entry->{enabled};
        push @list, $entry;
    }
    @list = sort {
        ($a->{priority} <=> $b->{priority})
        || ($a->{name} cmp $b->{name})
    } @list;
    return \@list;
}

sub filter_by_stage {
    my ($entries_ref, $stage) = @_;
    my $target = lc(trim_text($stage // ""));
    return $entries_ref if $target eq "" || $target eq "all";
    my @matched = grep { lc($_->{stage}) eq $target } @{$entries_ref};
    return \@matched;
}

sub filter_by_category {
    my ($entries_ref, $category) = @_;
    my $needle = lc(trim_text($category // ""));
    return $entries_ref if $needle eq "";
    my @matched = grep { index(lc($_->{category}), $needle) >= 0 } @{$entries_ref};
    return \@matched;
}

sub search_languages {
    my ($entries_ref, $query) = @_;
    my $q = lc(trim_text($query // ""));
    return $entries_ref if $q eq "";
    my @matched = grep {
        index(lc($_->{id}), $q) >= 0
        || index(lc($_->{name}), $q) >= 0
        || index(lc($_->{category}), $q) >= 0
        || index(lc($_->{note}), $q) >= 0
    } @{$entries_ref};
    return \@matched;
}

sub count_by_stage {
    my ($reg_ref) = @_;
    my %counts;
    for my $key (keys %{$reg_ref}) {
        my $st = $reg_ref->{$key}->{stage} || "unknown";
        $counts{$st}++;
    }
    return \%counts;
}

# ---------------------------------------------------------------------------
# Subroutines: Output Formatters (Plain, Summary, JSON, TSV)
# ---------------------------------------------------------------------------

sub escape_json {
    my ($val) = @_;
    return "" unless defined $val;
    $val =~ s/\\/\\\\/g;
    $val =~ s/"/\\"/g;
    $val =~ s/\n/\\n/g;
    $val =~ s/\r/\\r/g;
    $val =~ s/\t/\\t/g;
    return $val;
}

sub print_banner {
    my ($version, $mac_ver, $pause_until, $resume_date, $window) = @_;
    print "=" x 72 . "\n";
    printf "%s (%s) — Core: %s | Mac Edition: %s\n",
        $PROJECT_NAME, $PROJECT_CODENAME, $version, $mac_ver;
    printf "Pause Through: %s | Resume Date: %s | Target: %s\n",
        $pause_until, $resume_date, $window;
    printf "Bash Reference : %s\n", $BASH_MILESTONE;
    print "=" x 72 . "\n";
}

sub print_plain_list {
    my ($entries_ref) = @_;
    my $idx = 0;
    for my $e (@{$entries_ref}) {
        $idx++;
        my $status_flag = $e->{enabled} ? "ON " : "OFF";
        printf "%2d. [%s] %-8s | %-16s | stage=%-16s | ext=%-5s\n",
            $idx,
            $status_flag,
            $e->{name},
            $e->{stage},
            $e->{category},
            ($e->{extension} || "-");
        if ($e->{note} ne "") {
            print "     Note: $e->{note}\n";
        }
    }
}

sub print_compact_names {
    my ($entries_ref) = @_;
    my @names = map { $_->{name} } @{$entries_ref};
    print join(", ", @names) . "\n";
}

sub print_tsv {
    my ($entries_ref) = @_;
    print join("\t", qw(id name category stage extension enabled priority note)) . "\n";
    for my $e (@{$entries_ref}) {
        print join("\t",
            $e->{id},
            $e->{name},
            $e->{category},
            $e->{stage},
            $e->{extension},
            $e->{enabled},
            $e->{priority},
            $e->{note}
        ) . "\n";
    }
}

sub print_json {
    my ($entries_ref, $counts_ref, $version) = @_;
    print "{\n";
    printf "  \"project\": \"%s\",\n", escape_json($PROJECT_NAME);
    printf "  \"version\": \"%s\",\n", escape_json($version);
    printf "  \"mac_edition_version\": \"%s\",\n", escape_json($MAC_VERSION);
    printf "  \"pause_through\": \"%s\",\n", escape_json($PAUSE_UNTIL);
    printf "  \"resume_date\": \"%s\",\n", escape_json($RESUME_DATE);
    printf "  \"target_window\": \"%s\",\n", escape_json($TARGET_WINDOW);
    printf "  \"total_languages\": %d,\n", scalar(@{$entries_ref});

    print "  \"stage_counts\": {";
    my @stage_keys = sort keys %{$counts_ref};
    my @stage_pairs;
    for my $sk (@stage_keys) {
        push @stage_pairs, sprintf("\"%s\": %d", escape_json($sk), $counts_ref->{$sk});
    }
    print join(", ", @stage_pairs);
    print "},\n";

    print "  \"languages\": [\n";
    my $last = scalar(@{$entries_ref}) - 1;
    for my $i (0 .. $last) {
        my $e = $entries_ref->[$i];
        my $comma = ($i < $last) ? "," : "";
        printf "    {\"id\": \"%s\", \"name\": \"%s\", \"category\": \"%s\", \"stage\": \"%s\", \"extension\": \"%s\", \"enabled\": %s, \"priority\": %d, \"note\": \"%s\"}%s\n",
            escape_json($e->{id}),
            escape_json($e->{name}),
            escape_json($e->{category}),
            escape_json($e->{stage}),
            escape_json($e->{extension}),
            ($e->{enabled} ? "true" : "false"),
            $e->{priority},
            escape_json($e->{note}),
            $comma;
    }
    print "  ]\n";
    print "}\n";
}

sub print_summary_report {
    my ($reg_ref, $entries_ref, $counts_ref) = @_;
    my $total = scalar(keys %{$reg_ref});
    my $shown = scalar(@{$entries_ref});
    print "-" x 72 . "\n";
    printf "Registry Summary: %d total registered | %d matching current filter\n",
        $total, $shown;
    for my $st (sort keys %{$counts_ref}) {
        printf "  - %-18s : %d\n", $st, $counts_ref->{$st};
    }
    print "-" x 72 . "\n";
}

sub print_help {
    print <<"USAGE";
Usage: perl wmx_stack.pl [options]

Options:
  --format <plain|compact|tsv|json>   Output format (default: plain)
  --stage <all|milestone-reached|active|added>
                                      Filter languages by stage
  --category <text>                   Filter languages by category substring
  --search <text>                     Search name, id, category, or note
  --enabled-only                      Show only enabled language entries
  --version <ver>                     Override displayed version (default: $DEFAULT_VERSION)
  --summary                           Show registry summary block
  --help                              Display this help message
USAGE
}

# ---------------------------------------------------------------------------
# Subroutines: CLI Argument Parsing & Pipeline Execution
# ---------------------------------------------------------------------------

sub parse_cli_options {
    my %opts = (
        format       => "plain",
        stage        => "all",
        category     => "",
        search       => "",
        enabled_only => 0,
        version      => $DEFAULT_VERSION,
        summary      => 0,
        help         => 0,
    );

    my $ok = GetOptions(
        "format=s"      => \$opts{format},
        "stage=s"       => \$opts{stage},
        "category=s"    => \$opts{category},
        "search=s"      => \$opts{search},
        "enabled-only"  => \$opts{enabled_only},
        "version=s"     => \$opts{version},
        "summary"       => \$opts{summary},
        "help|h"        => \$opts{help},
    );

    if (!$ok) {
        warn "Invalid command-line option.\n";
        print_help();
        exit 1;
    }

    $opts{format} = lc(trim_text($opts{format}));
    my %valid_formats = map { $_ => 1 } qw(plain compact tsv json);
    if (!$valid_formats{$opts{format}}) {
        warn "Unsupported format '$opts{format}'. Falling back to 'plain'.\n";
        $opts{format} = "plain";
    }

    return \%opts;
}

sub run_pipeline {
    my ($opts_ref) = @_;

    if ($opts_ref->{help}) {
        print_help();
        return 0;
    }

    my $registry = build_registry(\@LANGUAGE_SPECS);
    my $entries  = sorted_entries($registry, $opts_ref->{enabled_only});
    my $counts   = count_by_stage($registry);

    $entries = filter_by_stage($entries, $opts_ref->{stage});
    $entries = filter_by_category($entries, $opts_ref->{category});
    $entries = search_languages($entries, $opts_ref->{search});

    if ($opts_ref->{format} eq "json") {
        print_json($entries, $counts, $opts_ref->{version});
        return 0;
    }

    if ($opts_ref->{format} eq "tsv") {
        print_tsv($entries);
        return 0;
    }

    if ($opts_ref->{format} eq "compact") {
        print_compact_names($entries);
        return 0;
    }

    print_banner(
        $opts_ref->{version},
        $MAC_VERSION,
        $PAUSE_UNTIL,
        $RESUME_DATE,
        $TARGET_WINDOW
    );
    print_plain_list($entries);

    if ($opts_ref->{summary}) {
        print_summary_report($registry, $entries, $counts);
    }

    return 0;
}

# ---------------------------------------------------------------------------
# Subroutines: Self-Check Helpers & Extended Language Metadata Helpers
# ---------------------------------------------------------------------------

sub find_entry_by_id {
    my ($reg_ref, $id) = @_;
    my $norm = normalize_id($id);
    return exists $reg_ref->{$norm} ? $reg_ref->{$norm} : undef;
}

sub list_extensions {
    my ($entries_ref) = @_;
    my @exts;
    for my $e (@{$entries_ref}) {
        push @exts, $e->{extension} if defined $e->{extension} && $e->{extension} ne "";
    }
    return \@exts;
}

sub format_entry_line {
    my ($entry) = @_;
    return sprintf("%s (%s): %s [%s]",
        $entry->{name},
        ($entry->{extension} || "no-ext"),
        $entry->{stage},
        $entry->{category}
    );
}

sub validate_registry {
    my ($reg_ref) = @_;
    my @errors;
    for my $k (sort keys %{$reg_ref}) {
        my $item = $reg_ref->{$k};
        if (!defined $item->{name} || $item->{name} eq "") {
            push @errors, "Missing name for key '$k'";
        }
        if (!defined $item->{stage} || $item->{stage} eq "") {
            push @errors, "Missing stage for language '$k'";
        }
    }
    return \@errors;
}

sub build_stage_index {
    my ($entries_ref) = @_;
    my %by_stage;
    for my $e (@{$entries_ref}) {
        my $st = $e->{stage} || "unknown";
        push @{$by_stage{$st}}, $e->{name};
    }
    return \%by_stage;
}

sub print_stage_groups {
    my ($entries_ref) = @_;
    my $groups = build_stage_index($entries_ref);
    for my $st (sort keys %{$groups}) {
        printf "[%s] => %s\n", $st, join(", ", @{$groups->{$st}});
    }
}

sub clone_entry {
    my ($orig) = @_;
    return undef unless ref $orig eq "HASH";
    my %copy = %{$orig};
    return \%copy;
}

sub toggle_entry_enabled {
    my ($reg_ref, $id, $state) = @_;
    my $item = find_entry_by_id($reg_ref, $id);
    return 0 unless defined $item;
    $item->{enabled} = ($state ? 1 : 0);
    return 1;
}

sub update_entry_note {
    my ($reg_ref, $id, $new_note) = @_;
    my $item = find_entry_by_id($reg_ref, $id);
    return 0 unless defined $item;
    $item->{note} = trim_text($new_note // "");
    return 1;
}

sub update_entry_stage {
    my ($reg_ref, $id, $new_stage) = @_;
    my $item = find_entry_by_id($reg_ref, $id);
    return 0 unless defined $item;
    my $clean_stage = trim_text($new_stage // "");
    return 0 if $clean_stage eq "";
    $item->{stage} = $clean_stage;
    return 1;
}

sub count_enabled_entries {
    my ($entries_ref) = @_;
    my $count = 0;
    for my $e (@{$entries_ref}) {
        $count++ if $e->{enabled};
    }
    return $count;
}

sub render_markdown_table {
    my ($entries_ref) = @_;
    my @lines;
    push @lines, "| Language | Category | Stage | Extension | Note |";
    push @lines, "| --- | --- | --- | --- | --- |";
    for my $e (@{$entries_ref}) {
        my $ext = $e->{extension} || "-";
        my $note = $e->{note} || "";
        $note =~ s/\|/\\|/g;
        push @lines, sprintf("| %s | %s | %s | `%s` | %s |",
            $e->{name}, $e->{category}, $e->{stage}, $ext, $note
        );
    }
    return join("\n", @lines) . "\n";
}

sub render_shell_array {
    my ($entries_ref, $var_name) = @_;
    $var_name ||= "WMX_LANGS";
    my @quoted = map { sprintf('"%s"', $_->{name}) } @{$entries_ref};
    return sprintf("%s=(\n  %s\n)\n", $var_name, join("\n  ", @quoted));
}

sub render_html_list {
    my ($entries_ref) = @_;
    my @out;
    push @out, "<ul>";
    for my $e (@{$entries_ref}) {
        push @out, sprintf("  <li>%s — %s</li>", $e->{name}, $e->{stage});
    }
    push @out, "</ul>";
    return join("\n", @out) . "\n";
}

sub filter_added_languages {
    my ($entries_ref) = @_;
    return filter_by_stage($entries_ref, "added");
}

sub filter_active_languages {
    my ($entries_ref) = @_;
    return filter_by_stage($entries_ref, "active");
}

sub filter_milestone_languages {
    my ($entries_ref) = @_;
    return filter_by_stage($entries_ref, "milestone-reached");
}

sub summarize_schedule {
    return sprintf(
        "Project=%s | Version=%s | PauseThrough=%s | Resume=%s | Window=%s",
        $PROJECT_NAME,
        $DEFAULT_VERSION,
        $PAUSE_UNTIL,
        $RESUME_DATE,
        $TARGET_WINDOW
    );
}

sub main {
    my $opts = parse_cli_options();
    my $rc   = run_pipeline($opts);
    exit $rc;
}

main();

# End of The Web Machine X Perl module runner (400 lines total).
