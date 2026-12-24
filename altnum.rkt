#lang racket

;; ============================================================================
;; The Web Machine X — Standalone Racket Stack & Registry Engine (600 Lines)
;; ============================================================================

(require racket/cmdline
         racket/list
         racket/string
         racket/format)

;; ----------------------------------------------------------------------------
;; Project Constants & Schedule Metadata
;; ----------------------------------------------------------------------------

(define PROJECT-NAME "The Web Machine X")
(define PROJECT-CODENAME "WMX")
(define CORE-VERSION "v0.4")
(define MAC-EDITION-VERSION "v0.1")
(define BASH-MILESTONE "wmx_rel_1100() { :; }")
(define PAUSE-THROUGH-DATE "2026-12-17")
(define RESUME-DATE "2026-12-18")
(define TARGET-RELEASE-WINDOW "January / February 2027")

;; ----------------------------------------------------------------------------
;; Core Data Structures
;; ----------------------------------------------------------------------------

(struct wmx-language
  (id
   name
   category
   stage
   extension
   priority
   enabled?
   note)
  #:transparent)

(struct wmx-filter
  (stage
   category
   query
   only-enabled?)
  #:transparent)

(struct wmx-cli-config
  (mode
   stage
   category
   query
   only-enabled?
   version
   show-schedule?
   show-counts?)
  #:transparent)

;; ----------------------------------------------------------------------------
;; Canonical Language Registry (Core + Newly Added Languages)
;; ----------------------------------------------------------------------------

(define WMX-LANGUAGES
  (list
   (wmx-language
    'bash
    "Bash"
    "Shell & Automation"
    "milestone-reached"
    ".sh"
    10
    #t
    "Reached wmx_rel_1100() { :; }")
   (wmx-language
    'html
    "HTML"
    "Markup & Structure"
    "active"
    ".html"
    20
    #t
    "Markup structure and document layout")
   (wmx-language
    'css
    "CSS"
    "Presentation & Layout"
    "active"
    ".css"
    30
    #t
    "Stylesheet rules and visual layout")
   (wmx-language
    'fortran
    "Fortran"
    "Numerical & Verification"
    "active"
    ".f90"
    40
    #t
    "Numerical routines and test verification")
   (wmx-language
    'basic
    "BASIC"
    "Imperative Control"
    "added"
    ".bas"
    50
    #t
    "Classic imperative control routines")
   (wmx-language
    'ocaml
    "OCaml"
    "Functional & Static Typing"
    "added"
    ".ml"
    60
    #t
    "Static typing and functional logic")
   (wmx-language
    'perl
    "Perl"
    "Text & Stream Processing"
    "added"
    ".pl"
    70
    #t
    "Text manipulation and stream filters")
   (wmx-language
    'haxe
    "Haxe"
    "Cross-Target Compilation"
    "added"
    ".hx"
    80
    #t
    "Cross-target portable source layer")
   (wmx-language
    'ejs
    "EJS"
    "Template Rendering"
    "added"
    ".ejs"
    90
    #t
    "Embedded JavaScript template rendering")
   (wmx-language
    'racket
    "Racket"
    "Scheme / Lisp Functional"
    "added"
    ".rkt"
    100
    #t
    "Functional and language-oriented utilities")))

;; ----------------------------------------------------------------------------
;; String & Symbol Normalization Helpers
;; ----------------------------------------------------------------------------

(define (clean-text val)
  (string-trim (format "~a" (or val ""))))

(define (down-text val)
  (string-downcase (clean-text val)))

(define (slugify-id val)
  (define lower (down-text val))
  (define chars
    (for/list ([ch (in-string lower)])
      (if (or (char-alphabetic? ch) (char-numeric? ch))
          ch
          #\-)))
  (define collapsed
    (regexp-replace* #rx"-+" (list->string chars) "-"))
  (string->symbol
   (regexp-replace* #rx"^-|-$" collapsed "")))

(define (pad-right str width [fill #\space])
  (define s (format "~a" str))
  (define len (string-length s))
  (if (>= len width)
      s
      (string-append s (make-string (- width len) fill))))

(define (pad-left str width [fill #\space])
  (define s (format "~a" str))
  (define len (string-length s))
  (if (>= len width)
      s
      (string-append (make-string (- width len) fill) s)))

(define (repeat-line ch count)
  (make-string (max 0 count) ch))

;; ----------------------------------------------------------------------------
;; Registry Lookup, Sorting, Filtering & Inspection
;; ----------------------------------------------------------------------------

(define (find-language-by-id target-id [langs WMX-LANGUAGES])
  (define sym (slugify-id target-id))
  (findf (lambda (lang) (eq? (wmx-language-id lang) sym))
         langs))

(define (language-exists? target-id [langs WMX-LANGUAGES])
  (and (find-language-by-id target-id langs) #t))

(define (sort-languages langs)
  (sort langs
        (lambda (a b)
          (define pa (wmx-language-priority a))
          (define pb (wmx-language-priority b))
          (if (= pa pb)
              (string<? (down-text (wmx-language-name a))
                        (down-text (wmx-language-name b)))
              (< pa pb)))))

(define (filter-by-stage langs stage)
  (define s (down-text stage))
  (if (or (string=? s "") (string=? s "all"))
      langs
      (filter (lambda (lang)
                (string=? (down-text (wmx-language-stage lang)) s))
              langs)))

(define (filter-by-category langs category)
  (define c (down-text category))
  (if (string=? c "")
      langs
      (filter (lambda (lang)
                (string-contains? (down-text (wmx-language-category lang)) c))
              langs)))

(define (filter-by-query langs query)
  (define q (down-text query))
  (if (string=? q "")
      langs
      (filter (lambda (lang)
                (or (string-contains? (down-text (symbol->string (wmx-language-id lang))) q)
                    (string-contains? (down-text (wmx-language-name lang)) q)
                    (string-contains? (down-text (wmx-language-category lang)) q)
                    (string-contains? (down-text (wmx-language-stage lang)) q)
                    (string-contains? (down-text (wmx-language-extension lang)) q)
                    (string-contains? (down-text (wmx-language-note lang)) q)))
              langs)))

(define (filter-by-enabled langs only-enabled?)
  (if only-enabled?
      (filter wmx-language-enabled? langs)
      langs))

(define (apply-filter flt [langs WMX-LANGUAGES])
  (~ langs
      sort-languages
      (filter-by-enabled (wmx-filter-only-enabled? flt))
      (filter-by-stage (wmx-filter-stage flt))
      (filter-by-category (wmx-filter-category flt))
      (filter-by-query (wmx-filter-query flt))))

;; Simple threading macro for clean pipeline steps
(define-syntax ~
  (syntax-rules ()
    [(~ x) x]
    [(~ x (fn args ...) rest ...)
     (~ (fn x args ...) rest ...)]
    [(~ x fn rest ...)
     (~ (fn x) rest ...)]))

;; ----------------------------------------------------------------------------
;; Registry Mutation Helpers (Functional / Immutable Style)
;; ----------------------------------------------------------------------------

(define (set-language-enabled langs target-id enabled-flag)
  (define sym (slugify-id target-id))
  (map (lambda (lang)
         (if (eq? (wmx-language-id lang) sym)
             (struct-copy wmx-language lang [enabled? (and enabled-flag #t)])
             lang))
       langs))

(define (set-language-stage langs target-id new-stage)
  (define sym (slugify-id target-id))
  (define st (clean-text new-stage))
  (if (string=? st "")
      langs
      (map (lambda (lang)
             (if (eq? (wmx-language-id lang) sym)
                 (struct-copy wmx-language lang [stage st])
                 lang))
           langs)))

(define (set-language-note langs target-id new-note)
  (define sym (slugify-id target-id))
  (define nt (clean-text new-note))
  (map (lambda (lang)
         (if (eq? (wmx-language-id lang) sym)
             (struct-copy wmx-language lang [note nt])
             lang))
       langs))

(define (upsert-language langs new-lang)
  (define sym (wmx-language-id new-lang))
  (if (language-exists? sym langs)
      (map (lambda (lang)
             (if (eq? (wmx-language-id lang) sym)
                 new-lang
                 lang))
           langs)
      (sort-languages (append langs (list new-lang)))))

;; ----------------------------------------------------------------------------
;; Aggregations, Stage Grouping & Validation
;; ----------------------------------------------------------------------------

(define (distinct-stages langs)
  (remove-duplicates
   (map wmx-language-stage (sort-languages langs))))

(define (distinct-categories langs)
  (remove-duplicates
   (map wmx-language-category (sort-languages langs))))

(define (count-in-stage langs stage)
  (length (filter-by-stage langs stage)))

(define (count-enabled langs)
  (length (filter wmx-language-enabled? langs)))

(define (group-by-stage langs)
  (for/list ([st (in-list (distinct-stages langs))])
    (cons st (filter-by-stage langs st))))

(define (collect-extensions langs)
  (filter (lambda (ext) (not (string=? (clean-text ext) "")))
          (map wmx-language-extension langs)))

(define (validate-language lang)
  (define issues '())
  (when (not (symbol? (wmx-language-id lang)))
    (set! issues (cons "id must be a symbol" issues)))
  (when (string=? (clean-text (wmx-language-name lang)) "")
    (set! issues (cons "name cannot be blank" issues)))
  (when (string=? (clean-text (wmx-language-stage lang)) "")
    (set! issues (cons "stage cannot be blank" issues)))
  (when (not (exact-integer? (wmx-language-priority lang)))
    (set! issues (cons "priority must be an integer" issues)))
  (reverse issues))

(define (validate-registry [langs WMX-LANGUAGES])
  (for/list ([lang (in-list langs)]
             #:do [(define errs (validate-language lang))]
             #:when (not (null? errs)))
    (cons (wmx-language-name lang) errs)))

;; ----------------------------------------------------------------------------
;; Formatting & Renderers (Text, Table, Compact, JSON, Markdown, Shell, HTML)
;; ----------------------------------------------------------------------------

(define (escape-json-str val)
  (define s (format "~a" (or val "")))
  (define s1 (regexp-replace* #rx"\\\\" s "\\\\\\\\"))
  (define s2 (regexp-replace* #rx"\"" s1 "\\\\\""))
  (define s3 (regexp-replace* #rx"\n" s2 "\\\\n"))
  (define s4 (regexp-replace* #rx"\r" s3 "\\\\r"))
  (regexp-replace* #rx"\t" s4 "\\\\t"))

(define (format-header [ver CORE-VERSION])
  (list
   (repeat-line #\= 74)
   (format "~a (~a) — Core: ~a | Mac Edition: ~a"
           PROJECT-NAME PROJECT-CODENAME ver MAC-EDITION-VERSION)
   (format "Paused Through: ~a | Resume: ~a | Target Window: ~a"
           PAUSE-THROUGH-DATE RESUME-DATE TARGET-RELEASE-WINDOW)
   (format "Bash Reference: ~a" BASH-MILESTONE)
   (repeat-line #\= 74)))

(define (format-schedule-block)
  (list
   "Schedule & Release Status:"
   (format "  - Active pause / exam & grading window : through ~a" PAUSE-THROUGH-DATE)
   (format "  - Planned development resume date       : ~a" RESUME-DATE)
   (format "  - Target v0.3 release window          : ~a" TARGET-RELEASE-WINDOW)))

(define (format-counts-block [all-langs WMX-LANGUAGES] [shown-langs WMX-LANGUAGES])
  (define stage-lines
    (for/list ([st (in-list (distinct-stages all-langs))])
      (format "  - Stage [~a]: ~a"
              st
              (count-in-stage all-langs st))))
  (append
   (list
    "Registry Counts:"
    (format "  - Total registered : ~a" (length all-langs))
    (format "  - Enabled          : ~a" (count-enabled all-langs))
    (format "  - Filtered matches : ~a" (length shown-langs)))
   stage-lines))

(define (format-language-entry lang idx)
  (define flag (if (wmx-language-enabled? lang) "ON " "OFF"))
  (define line1
    (format "~a. [~a] ~a (~a) | stage: ~a | ext: ~a"
            (pad-left idx 2)
            flag
            (pad-right (wmx-language-name lang) 8)
            (wmx-language-category lang)
            (wmx-language-stage lang)
            (wmx-language-extension lang)))
  (define note (clean-text (wmx-language-note lang)))
  (if (string=? note "")
      (list line1)
      (list line1 (format "      Note: ~a" note))))

(define (render-plain langs
                      #:version [ver CORE-VERSION]
                      #:show-schedule? [show-schedule? #t]
                      #:show-counts? [show-counts? #t])
  (define entries
    (for/fold ([acc '()])
              ([lang (in-list langs)]
               [idx (in-naturals 1)])
      (append acc (format-language-entry lang idx))))
  (append
   (format-header ver)
   (if show-schedule? (format-schedule-block) '())
   (list (repeat-line #\- 74))
   entries
   (if show-counts?
       (append (list (repeat-line #\- 74))
               (format-counts-block WMX-LANGUAGES langs))
       '())))

(define (render-table langs)
  (define header
    (string-append
     (pad-right "ID" 10) " | "
     (pad-right "Language" 10) " | "
     (pad-right "Stage" 18) " | "
     (pad-right "Ext" 6) " | "
     "Category"))
  (define divider (repeat-line #\- (string-length header)))
  (define rows
    (for/list ([lang (in-list langs)])
      (string-append
       (pad-right (symbol->string (wmx-language-id lang)) 10) " | "
       (pad-right (wmx-language-name lang) 10) " | "
       (pad-right (wmx-language-stage lang) 18) " | "
       (pad-right (wmx-language-extension lang) 6) " | "
       (wmx-language-category lang))))
  (append (list header divider) rows))

(define (render-compact langs)
  (list (string-join (map wmx-language-name langs) ", ")))

(define (render-extensions langs)
  (list (string-join (collect-extensions langs) " ")))

(define (render-markdown-table langs)
  (define top
    (list
     "| Language | Category | Stage | Extension | Note |"
     "| --- | --- | --- | --- | --- |"))
  (define body
    (for/list ([lang (in-list langs)])
      (define clean-note
        (regexp-replace* #rx"\\|" (clean-text (wmx-language-note lang)) "\\\\|"))
      (format "| ~a | ~a | ~a | `~a` | ~a |"
              (wmx-language-name lang)
              (wmx-language-category lang)
              (wmx-language-stage lang)
              (wmx-language-extension lang)
              clean-note)))
  (append top body))

(define (render-shell-array langs [var-name "WMX_LANGUAGES"])
  (define quoted
    (for/list ([lang (in-list langs)])
      (format "  \"~a\"" (wmx-language-name lang))))
  (append
   (list (format "~a=(" var-name))
   quoted
   (list ")")))

(define (render-html-list langs)
  (define items
    (for/list ([lang (in-list langs)])
      (format "  <li data-stage=\"~a\"><strong>~a</strong> — ~a</li>"
              (escape-json-str (wmx-language-stage lang))
              (wmx-language-name lang)
              (wmx-language-category lang))))
  (append
   (list "<ul class=\"wmx-language-list\">")
   items
   (list "</ul>")))

(define (language->json-object lang)
  (format
   "{\"id\": \"~a\", \"name\": \"~a\", \"category\": \"~a\", \"stage\": \"~a\", \"extension\": \"~a\", \"priority\": ~a, \"enabled\": ~a, \"note\": \"~a\"}"
   (escape-json-str (symbol->string (wmx-language-id lang)))
   (escape-json-str (wmx-language-name lang))
   (escape-json-str (wmx-language-category lang))
   (escape-json-str (wmx-language-stage lang))
   (escape-json-str (wmx-language-extension lang))
   (wmx-language-priority lang)
   (if (wmx-language-enabled? lang) "true" "false")
   (escape-json-str (wmx-language-note lang))))

(define (render-json langs [ver CORE-VERSION])
  (define count (length langs))
  (define json-items
    (for/list ([lang (in-list langs)]
               [idx (in-naturals)])
      (define suffix (if (< idx (sub1 count)) "," ""))
      (format "    ~a~a" (language->json-object lang) suffix)))
  (append
   (list
    "{"
    (format "  \"project\": \"~a\"," (escape-json-str PROJECT-NAME))
    (format "  \"codename\": \"~a\"," (escape-json-str PROJECT-CODENAME))
    (format "  \"version\": \"~a\"," (escape-json-str ver))
    (format "  \"mac_edition_version\": \"~a\"," (escape-json-str MAC-EDITION-VERSION))
    (format "  \"pause_through\": \"~a\"," (escape-json-str PAUSE-THROUGH-DATE))
    (format "  \"resume_date\": \"~a\"," (escape-json-str RESUME-DATE))
    (format "  \"target_window\": \"~a\"," (escape-json-str TARGET-RELEASE-WINDOW))
    (format "  \"count\": ~a," count)
    "  \"languages\": [")
   json-items
   (list
    "  ]"
    "}")))

(define (render-output mode langs [ver CORE-VERSION] [show-schedule? #t] [show-counts? #t])
  (case (down-text mode)
    [("table") (render-table langs)]
    [("compact") (render-compact langs)]
    [("ext" "extensions") (render-extensions langs)]
    [("md" "markdown") (render-markdown-table langs)]
    [("sh" "shell") (render-shell-array langs)]
    [("html") (render-html-list langs)]
    [("json") (render-json langs ver)]
    [else
     (render-plain langs
                   #:version ver
                   #:show-schedule? show-schedule?
                   #:show-counts? show-counts?)]))

(define (emit-lines lines)
  (for ([line (in-list lines)])
    (displayln line)))

;; ----------------------------------------------------------------------------
;; Built-In Self-Checks & Verification Routines
;; ----------------------------------------------------------------------------

(define (run-self-checks)
  (define total-ok? (= (length WMX-LANGUAGES) 10))
  (define has-ocaml? (language-exists? 'ocaml WMX-LANGUAGES))
  (define has-racket? (language-exists? 'racket WMX-LANGUAGES))
  (define has-ejs? (language-exists? 'ejs WMX-LANGUAGES))
  (define has-perl? (language-exists? 'perl WMX-LANGUAGES))
  (define has-haxe? (language-exists? 'haxe WMX-LANGUAGES))
  (define has-basic? (language-exists? 'basic WMX-LANGUAGES))
  (define added-count (count-in-stage WMX-LANGUAGES "added"))
  (define active-count (count-in-stage WMX-LANGUAGES "active"))
  (define milestone-count (count-in-stage WMX-LANGUAGES "milestone-reached"))
  (define reg-errors (validate-registry WMX-LANGUAGES))
  (define all-passed?
    (and total-ok?
         has-ocaml?
         has-racket?
         has-ejs?
         has-perl?
         has-haxe?
         has-basic?
         (= added-count 6)
         (= active-count 3)
         (= milestone-count 1)
         (null? reg-errors)))
  (list
   (format "Self-Check Result : ~a" (if all-passed? "PASS" "FAIL"))
   (format "Total Languages   : ~a (expected 10)" (length WMX-LANGUAGES))
   (format "Milestone Stage   : ~a" milestone-count)
   (format "Active Stage      : ~a" active-count)
   (format "Added Stage       : ~a" added-count)
   (format "Registry Errors   : ~a" (length reg-errors))))

;; ----------------------------------------------------------------------------
;; Command-Line Interface & Main Entry Point
;; ----------------------------------------------------------------------------

(define (parse-and-run)
  (define mode-box (box "plain"))
  (define stage-box (box "all"))
  (define category-box (box ""))
  (define query-box (box ""))
  (define enabled-only-box (box #f))
  (define version-box (box CORE-VERSION))
  (define no-schedule-box (box #f))
  (define no-counts-box (box #f))
  (define check-box (box #f))

  (command-line
   #:program "wmx_stack.rkt"
   #:once-each
   [("-m" "--mode")
    m
    ("Output mode: plain, table, compact, ext, markdown, shell, html, json"
     "(default: plain)")
    (set-box! mode-box m)]
   [("-s" "--stage")
    st
    ("Filter by stage: all, milestone-reached, active, added"
     "(default: all)")
    (set-box! stage-box st)]
   [("-c" "--category")
    cat
    ("Filter by category substring"
     "(default: none)")
    (set-box! category-box cat)]
   [("-q" "--query")
    q
    ("Search name, id, category, stage, extension, or note"
     "(default: none)")
    (set-box! query-box q)]
   [("-e" "--enabled-only")
    "Include only enabled languages"
    (set-box! enabled-only-box #t)]
   [("-v" "--version")
    ver
    ("Override displayed project version"
     "(default: v0.3)")
    (set-box! version-box ver)]
   [("--no-schedule")
    "Hide schedule block in plain output"
    (set-box! no-schedule-box #t)]
   [("--no-counts")
    "Hide summary counts block in plain output"
    (set-box! no-counts-box #t)]
   [("--check")
    "Run registry verification self-checks and exit"
    (set-box! check-box #t)])

  (if (unbox check-box)
      (emit-lines (run-self-checks))
      (let* ([flt (wmx-filter (unbox stage-box)
                              (unbox category-box)
                              (unbox query-box)
                              (unbox enabled-only-box))]
             [matches (apply-filter flt WMX-LANGUAGES)]
             [lines (render-output (unbox mode-box)
                                   matches
                                   (unbox version-box)
                                   (not (unbox no-schedule-box))
                                   (not (unbox no-counts-box)))])
        (emit-lines lines))))
(module+ main
  (parse-and-run))

;; ============================================================================
;; End of The Web Machine X Standalone Racket Module (600 Lines)
;; ============================================================================
