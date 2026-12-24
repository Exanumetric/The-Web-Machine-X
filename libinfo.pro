% ============================================================================
% The Web Machine X - Prolog Logic & Stack Registry Engine (wmx_registry.pl)
% Author: Solo Contributor (The Web Machine X)
% Runtime: SWI-Prolog (swipl -q -s wmx_registry.pl -g main -t halt)
% ============================================================================

% This source is compiled as a single, non-module program by GNU Prolog.

writeln(Term) :-
    write(Term),
    nl.

% ----------------------------------------------------------------------------
% 1. Core Facts: All 40 Entries of The Web Machine X
%    language_entry(Name, Category, Paradigm, Stage, LinuxTool).
% ----------------------------------------------------------------------------

% Web, Markup & Styles (7)
language_entry(html,       web_markup,   declarative,  active,            'tidy').
language_entry(css,        web_markup,   declarative,  active,            'sassc').
language_entry(scss,       web_markup,   declarative,  added,             'sassc').
language_entry(json,       data_format,  declarative,  added,             'jq').
language_entry(javascript, web_runtime,  multiparadigm,active,            'node').
language_entry(typescript, web_runtime,  typed_oo,     added,             'tsc').
language_entry(ejs,        templating,   procedural,   added,             'ejs').

% Shell & Scripting (7)
language_entry(bash,       shell,        imperative,   milestone_reached, 'bash').
language_entry(zsh,        shell,        imperative,   added,             'zsh').
language_entry(fish,       shell,        imperative,   added,             'fish').
language_entry(perl,       scripting,    multiparadigm,added,             'perl').
language_entry(php,        scripting,    multiparadigm,added,             'php').
language_entry(python,     scripting,    multiparadigm,added,             'python3').
language_entry(ruby,       scripting,    object_oriented,added,           'ruby').

% Systems & Classic Compiled (10)
language_entry(assembly,   systems,      low_level,    added,             'nasm').
language_entry(c,          systems,      procedural,   added,             'gcc').
language_entry(cpp,        systems,      multiparadigm,added,             'g++').
language_entry(rust,       systems,      systems_safe, milestone_reached, 'rustc').
language_entry(d,          systems,      multiparadigm,added,             'ldc2').
language_entry(crystal,    systems,      object_oriented,added,           'crystal').
language_entry(pascal,     classic,      procedural,   added,             'fpc').
language_entry(cobol,      classic,      procedural,   added,             'cobc').
language_entry(fortran,    scientific,   procedural,   active,            'gfortran').
language_entry(basic,      classic,      procedural,   added,             'fbc').

% JVM, .NET & App (6)
language_entry(java,       jvm,          object_oriented,added,           'javac').
language_entry(kotlin,     jvm,          multiparadigm,added,             'kotlinc').
language_entry(scala,      jvm,          functional_oo,added,             'scalac').
language_entry(csharp,     dotnet,       object_oriented,added,           'dotnet').
language_entry(dart,       app_runtime,  object_oriented,added,           'dart').
language_entry(haxe,       cross_target, object_oriented,added,           'haxe').

% Functional, Lisp, Logic & Data (10)
language_entry(ocaml,      ml_family,    functional,   added,             'ocamlopt').
language_entry(haskell,    pure_fp,      functional,   added,             'ghc').
language_entry(fsharp,     ml_family,    functional,   added,             'dotnet').
language_entry(elm,        pure_fp,      functional,   added,             'elm').
language_entry(clojure,    lisp_family,  functional,   added,             'clojure').
language_entry(lisp,       lisp_family,  multiparadigm,added,             'sbcl').
language_entry(racket,     lisp_family,  multiparadigm,added,             'racket').
language_entry(prolog,     logic,        declarative,  added,             'swipl').
language_entry(octave,     scientific,   array_math,   added,             'octave').
language_entry(sql,        query,        declarative,  added,             'sqlite3').

% ----------------------------------------------------------------------------
% 2. File Extensions & Module Bindings
% ----------------------------------------------------------------------------

file_extension(html,       '.html').
file_extension(css,        '.css').
file_extension(scss,       '.scss').
file_extension(json,       '.json').
file_extension(javascript, '.js').
file_extension(typescript, '.ts').
file_extension(ejs,        '.ejs').
file_extension(bash,       '.sh').
file_extension(zsh,        '.zsh').
file_extension(fish,       '.fish').
file_extension(perl,       '.pl').
file_extension(php,        '.php').
file_extension(python,     '.py').
file_extension(ruby,       '.rb').
file_extension(assembly,   '.asm').
file_extension(c,          '.c').
file_extension(cpp,        '.cpp').
file_extension(rust,       '.rs').
file_extension(d,          '.d').
file_extension(crystal,    '.cr').
file_extension(pascal,     '.pas').
file_extension(cobol,      '.cob').
file_extension(fortran,    '.f90').
file_extension(basic,      '.bas').
file_extension(java,       '.java').
file_extension(kotlin,     '.kt').
file_extension(scala,      '.scala').
file_extension(csharp,     '.cs').
file_extension(dart,       '.dart').
file_extension(haxe,       '.hx').
file_extension(ocaml,      '.ml').
file_extension(haskell,    '.hs').
file_extension(fsharp,     '.fsx').
file_extension(elm,        '.elm').
file_extension(clojure,    '.clj').
file_extension(lisp,       '.lisp').
file_extension(racket,     '.rkt').
file_extension(prolog,     '.pl').
file_extension(octave,     '.m').
file_extension(sql,        '.sql').

% Named Mount Modules inside The Web Machine X
named_module(rust,    'mountnum.rs',     numeric_verification).
named_module(kotlin,  'mountsys.kt',     system_inspection).
named_module(dart,    'mountcore.dart',  core_orchestration).
named_module(fsharp,  'infomount.fsx',   metadata_summary).
named_module(php,     'webmount.php',    http_gateway).
named_module(lisp,    'mountconfig.lisp',config_forms).
named_module(octave,  'mountfile.m',     matrix_diagnostics).
named_module(perl,    'wmx_registry.pl', registry_runner).
named_module(racket,  'wmx_cli.rkt',     cli_inspector).
named_module(haxe,    'ModuleBase.hx',   polymorphic_model).
named_module(prolog,  'wmx_registry.pl', logic_inference).

% ----------------------------------------------------------------------------
% 3. Hardware & OS Targets (Linux-First, Zero Proprietary Lock-In)
% ----------------------------------------------------------------------------

supported_os(fedora_linux).
supported_os(void_linux).
supported_os(macos_edition_target).

target_hardware(thinkpad_john,      fedora_linux, primary).
target_hardware(thinkpad_line,      void_linux,   verified).
target_hardware(panasonic_letsnote, fedora_linux, verified).
target_hardware(toughbook,          void_linux,   verified).
target_hardware(toughpad,           fedora_linux, verified).
target_hardware(framework_laptop,   fedora_linux, verified).
target_hardware(thinkbook,          fedora_linux, verified).
target_hardware(chromebook_linux,   void_linux,   verified).

supports_platform(Lang, OS) :-
    language_entry(Lang, _, _, _, _),
    supported_os(OS),
    OS \= none.

% ----------------------------------------------------------------------------
% 4. Semantic Classification Rules
% ----------------------------------------------------------------------------

paradigm_member(Lang, Paradigm) :-
    language_entry(Lang, _, Paradigm, _, _).

is_shell(Lang) :-
    language_entry(Lang, shell, _, _, _).

is_lisp_family(Lang) :-
    language_entry(Lang, lisp_family, _, _, _).

is_ml_family(Lang) :-
    language_entry(Lang, ml_family, _, _, _).

is_pure_functional(Lang) :-
    language_entry(Lang, pure_fp, _, _, _).

is_web_frontend(Lang) :-
    member(Lang, [html, css, scss, javascript, typescript, ejs, elm]).

is_systems_tier(Lang) :-
    language_entry(Lang, systems, _, _, _).

is_jvm_language(Lang) :-
    language_entry(Lang, jvm, _, _, _).

is_scientific_or_data(Lang) :-
    member(Lang, [fortran, octave, sql, json, prolog]).

can_compile_native(Lang) :-
    member(Lang, [
        assembly, c, cpp, rust, d, crystal,
        pascal, cobol, fortran, basic,
        ocaml, haskell, haxe, prolog
    ]).

% ----------------------------------------------------------------------------
% 5. Pipeline & Dependency Graph
% ----------------------------------------------------------------------------

depends_on(scss,       css).
depends_on(typescript, javascript).
depends_on(elm,        javascript).
depends_on(ejs,        html).
depends_on(ejs,        javascript).
depends_on(kotlin,     java).
depends_on(scala,      java).
depends_on(clojure,    java).
depends_on(fsharp,     csharp).
depends_on(c,          assembly).
depends_on(cpp,        c).
depends_on(haxe,       javascript).
depends_on(haxe,       cpp).

% Transitive dependency resolution with cycle guard
requires_transitive(Lang, Dep) :-
    requires_path(Lang, Dep, [Lang]).

requires_path(Lang, Dep, Visited) :-
    depends_on(Lang, Dep),
    \+ member(Dep, Visited).
requires_path(Lang, Dep, Visited) :-
    depends_on(Lang, Mid),
    \+ member(Mid, Visited),
    requires_path(Mid, Dep, [Mid | Visited]).

% Build pipeline stages for The Web Machine X
pipeline_step(1, shell_bootstrap,   [bash, zsh, fish]).
pipeline_step(2, config_and_schema, [json, sql, lisp, prolog]).
pipeline_step(3, systems_kernels,   [assembly, c, cpp, rust, d, crystal]).
pipeline_step(4, classic_compute,   [fortran, cobol, pascal, basic, octave]).
pipeline_step(5, typed_functional,  [ocaml, haskell, fsharp, racket, clojure]).
pipeline_step(6, runtime_bridges,   [java, kotlin, scala, csharp, dart, haxe]).
pipeline_step(7, scripting_glue,    [perl, python, ruby, php]).
pipeline_step(8, web_presentation,  [html, css, scss, javascript, typescript, ejs, elm]).

resolve_pipeline(StepNum, Resolved) :-
    pipeline_step(StepNum, StageName, Langs),
    findall(Lang-Tool, (
        member(Lang, Langs),
        language_entry(Lang, _, _, _, Tool)
    ), Pairs),
    Resolved = stage(StepNum, StageName, Pairs).

% ----------------------------------------------------------------------------
% 6. Release & Milestone Logic (v0.2 -> v0.3 -> v0.4)
% ----------------------------------------------------------------------------

release_milestone(v0_2, completed, [bash, html, css, fortran, rust]).
release_milestone(v0_3, planned_jan_feb_2027, [
    basic, ocaml, perl, haxe, ejs, racket,
    zsh, clojure, d, crystal,
    javascript, typescript, php, ruby, python,
    java, kotlin, scala, csharp, dart,
    sql, assembly, c, cpp,
    haskell, elm, json, octave, scss,
    cobol, pascal, fsharp, lisp, fish, prolog
]).
release_milestone(v0_4, planned_post_v0_3, [lisp, octave]).

check_release_readiness(Lang, Status) :-
    language_entry(Lang, _, _, Stage, _),
    (   Stage == milestone_reached -> Status = ready_verified
    ;   Stage == active            -> Status = ready_active
    ;   Stage == added             -> Status = queued_for_v0_3
    ;   Status = unknown
    ).

% ----------------------------------------------------------------------------
% 7. Schedule & Solo Authorship Policy Encoding
% ----------------------------------------------------------------------------

project_owner(solo_author).
external_collaborators(0).
daily_rest_cutoff_hour(21).
daily_rest_cutoff_minute(37).

% Mandatory pause window: Dec 7, 2026 through Dec 17, 2026
active_pause_period(date(2026, 12, 7), date(2026, 12, 17), exams_and_taekwondo_grading).
resumption_date(date(2026, 12, 18)).

development_allowed(date(Y, M, D), Hour, Minute, Decision) :-
    (   (Hour > 21 ; (Hour =:= 21, Minute >= 37))
    ->  Decision = rest_cutoff_enforced
    ;   (Y =:= 2026, M =:= 12, D >= 7, D =< 17)
    ->  Decision = paused_for_exams_and_grading
    ;   Decision = active_development_window
    ).

% ----------------------------------------------------------------------------
% 8. Query & Aggregation Predicates
% ----------------------------------------------------------------------------

stack_count(Count) :-
    findall(L, language_entry(L, _, _, _, _), All),
    length(All, Count).

query_by_paradigm(Paradigm, Matches) :-
    findall(Lang, paradigm_member(Lang, Paradigm), Matches).

query_by_stage(Stage, Matches) :-
    findall(Lang, language_entry(Lang, _, _, Stage, _), Matches).

query_by_category(Category, Matches) :-
    findall(Lang, language_entry(Lang, Category, _, _, _), Matches).

native_compiled_list(Matches) :-
    findall(Lang, (
        language_entry(Lang, _, _, _, _),
        can_compile_native(Lang)
    ), Matches).

validate_unique_entries(IsUnique) :-
    findall(L, language_entry(L, _, _, _, _), Raw),
    sort(Raw, Unique),
    length(Raw, N1),
    length(Unique, N2),
    (N1 =:= N2 -> IsUnique = true ; IsUnique = false).

validate_all_have_extensions(Missing) :-
    findall(L, (
        language_entry(L, _, _, _, _),
        \+ file_extension(L, _)
    ), Missing).

validate_all_have_tools(Missing) :-
    findall(L, (
        language_entry(L, _, _, _, Tool),
        Tool == ''
    ), Missing).

% ----------------------------------------------------------------------------
% 9. Complexity & Structural Metrics for the Logic Engine
% ----------------------------------------------------------------------------

predicate_complexity(language_entry,      'O(1) indexed lookup').
predicate_complexity(stack_count,         'O(N) where N = 40 entries').
predicate_complexity(requires_transitive, 'O(V + E) DFS with visited guard').
predicate_complexity(resolve_pipeline,    'O(N) across 8 ordered stages').
predicate_complexity(audit_stack,         'O(N log N) uniqueness + full scan').

% ----------------------------------------------------------------------------
% 10. Formatted Reporting & Audit Output
% ----------------------------------------------------------------------------

print_banner :-
    writeln('===================================================================='),
    writeln(' The Web Machine X v0.4 - Prolog Logic Registry & Inference Engine'),
    writeln(' Solo Author | Zero Proprietary Dependencies | Linux Stack'),
    writeln('====================================================================').

print_section(Title) :-
    nl,
    format('--- ~w ---~n', [Title]).

print_list_inline([], _) :- nl.
print_list_inline([H], _) :-
    format('~w~n', [H]).
print_list_inline([H | T], Sep) :-
    T \= [],
    format('~w~w', [H, Sep]),
    print_list_inline(T, Sep).

print_pipeline :-
    print_section('8-Stage Execution Pipeline'),
    forall(between(1, 8, Step), (
        resolve_pipeline(Step, stage(Step, Name, Pairs)),
        format('  Stage ~d (~w): ', [Step, Name]),
        print_pairs(Pairs)
    )).

print_pairs([]) :- nl.
print_pairs([Lang-Tool]) :-
    format('~w [~w]~n', [Lang, Tool]).
print_pairs([Lang-Tool | Rest]) :-
    Rest \= [],
    format('~w [~w], ', [Lang, Tool]),
    print_pairs(Rest).

print_named_modules :-
    print_section('Named Mount Modules'),
    forall(named_module(Lang, File, Role), (
        format('  ~w -> ~w (~w)~n', [Lang, File, Role])
    )).

print_family_groups :-
    print_section('Language Family & Tier Queries'),
    findall(S, is_shell(S), Shells),
    write('  Shells:          '), print_list_inline(Shells, ', '),
    findall(L, is_lisp_family(L), Lisps),
    write('  Lisp Family:     '), print_list_inline(Lisps, ', '),
    findall(M, is_ml_family(M), MLs),
    write('  ML Family:       '), print_list_inline(MLs, ', '),
    findall(F, is_pure_functional(F), PureFP),
    write('  Pure Functional: '), print_list_inline(PureFP, ', '),
    findall(W, is_web_frontend(W), WebFE),
    write('  Web Frontend:    '), print_list_inline(WebFE, ', '),
    findall(Y, is_systems_tier(Y), SysTier),
    write('  Systems Tier:    '), print_list_inline(SysTier, ', '),
    native_compiled_list(Native),
    write('  Native Compiled: '), print_list_inline(Native, ', ').

print_dependency_chains :-
    print_section('Sample Transitive Dependency Resolution'),
    forall(member(Target, [typescript, ejs, kotlin, cpp, haxe]), (
        findall(Dep, requires_transitive(Target, Dep), Deps),
        format('  ~w requires -> ', [Target]),
        print_list_inline(Deps, ' -> ')
    )).

audit_stack :-
    print_banner,
    stack_count(Count),
    validate_unique_entries(UniqueOk),
    validate_all_have_extensions(MissingExt),
    validate_all_have_tools(MissingTools),
    external_collaborators(Collabs),
    print_section('Registry Integrity Audit'),
    format('  Total Registered Entries : ~d~n', [Count]),
    format('  All Entries Unique       : ~w~n', [UniqueOk]),
    format('  Missing Extensions       : ~w~n', [MissingExt]),
    format('  Missing Linux Toolchains : ~w~n', [MissingTools]),
    format('  External Collaborators   : ~d (100%% Solo Authored)~n', [Collabs]),
    query_by_stage(milestone_reached, Reached),
    query_by_stage(active, Active),
    query_by_stage(added, Added),
    length(Reached, RCount),
    length(Active, ACount),
    length(Added, AddCount),
    format('  Stage Breakdown          : ~d milestone_reached, ~d active, ~d added~n',
           [RCount, ACount, AddCount]),
    print_family_groups,
    print_pipeline,
    print_named_modules,
    print_dependency_chains.

% ----------------------------------------------------------------------------
% 11. Interactive Query Mode (Optional CLI Inspection)
% ----------------------------------------------------------------------------

interactive_help :-
    writeln('Commands: audit. | count. | native. | shells. | lisps. | schedule. | quit.').
handle_command(quit) :-
    writeln('Exiting The Web Machine X Prolog Engine.').
handle_command(audit) :-
    audit_stack,
    interactive_loop.
handle_command(count) :-
    stack_count(N),
    format('Stack size: ~d entries.~n', [N]),
    interactive_loop.
handle_command(native) :-
    native_compiled_list(L),
    write('Native targets: '), print_list_inline(L, ', '),
    interactive_loop.
handle_command(shells) :-
    findall(S, is_shell(S), L),
    write('Shells: '), print_list_inline(L, ', '),
    interactive_loop.
handle_command(lisps) :-
    findall(X, is_lisp_family(X), L),
    write('Lisp family: '), print_list_inline(L, ', '),
    interactive_loop.
handle_command(schedule) :-
    development_allowed(date(2026, 12, 14), 22, 46, Status),
    resumption_date(date(Y, M, D)),
    format('Current status: ~w | Resumption date: ~d-~d-~d~n', [Status, Y, M, D]),
    interactive_loop.
handle_command(Other) :-
    (   language_entry(Other, Cat, Par, Stage, Tool)
    ->  check_release_readiness(Other, Ready),
        format('~w => category: ~w, paradigm: ~w, stage: ~w (~w), tool: ~w~n',
               [Other, Cat, Par, Stage, Ready, Tool])
    ;   writeln('Unknown command or language. Type audit. or quit.')
    ),
    interactive_loop.

interactive_loop :-
    write('wmx-prolog> '),
    flush_output,
    read(Cmd),
    handle_command(Cmd).

% ----------------------------------------------------------------------------
% 12. Entry Point
% ----------------------------------------------------------------------------

main :-
    audit_stack,
    print_section('Schedule Gate Check (2026-12-14 22:46)'),
    development_allowed(date(2026, 12, 14), 22, 46, Decision),
    resumption_date(date(RY, RM, RD)),
    format('  Gate Decision   : ~w~n', [Decision]),
    format('  Resume Build On : ~d-~d-~d~n', [RY, RM, RD]),
    writeln('====================================================================').

:- initialization(main).
