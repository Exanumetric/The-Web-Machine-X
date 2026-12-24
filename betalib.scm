;;; ============================================================================
;;; source: betalib.scm (From The Web Machine X)
;;; Serious, self-contained Scheme utility & verification suite
;;; Modules:
;;;   1. System utilities and configuration
;;;   2. Mathematical functions
;;;   3. List and sequence processing
;;;   4. String and text processing
;;;   5. Diagnostics and logging
;;;   6. Tests and demonstrations
;;; ============================================================================

(import (except (scheme base)
                 member for-each expt map assoc error)
        (except (scheme char)
                 string-downcase string-upcase)
        (scheme complex)
        (scheme file)
        (except (scheme inexact) nan?)
        (scheme process-context)
        (scheme read)
        (scheme time)
        (scheme write))

;;; ============================================================================
;;; 1. SYSTEM UTILITIES AND CONFIGURATION
;;; ============================================================================

;; Default configuration table represented as an immutable association list
;; of (key . value) pairs where values are structured settings.
(define *default-config*
  '((profile-name       . "bento-serious")
    (chassis-style      . "matte-black-rectangular")
    (rest-cutoff-hour   . 21)
    (rest-cutoff-minute . 37)
    (max-log-depth      . 64)
    (strict-mode        . #t)
    (mount-root         . "/mnt/webmachine")
    (target-release     . "2026-12-18")))

;; Mutable runtime configuration parameter holding the active alist.
(define *active-config*
  (make-parameter *default-config*))

;; Safely fetch an environment variable, returning fallback if unset or empty.
(define (env-or-default var-name fallback)
  (let ((raw (get-environment-variable var-name)))
    (if (and raw (> (string-length raw) 0))
        raw
        fallback)))

;; Parse an integer from a string, returning fallback on failure or non-integer.
(define (parse-strict-integer str fallback)
  (if (string? str)
      (let ((n (string->number str)))
        (if (and n (integer? n) (exact? n))
            n
            fallback))
      fallback))

;; Parse a boolean flag from strings like "1", "true", "yes", "on".
(define (parse-strict-boolean str fallback)
  (if (not (string? str))
      fallback
      (let ((lower (string-downcase str)))
        (cond
          ((member lower '("1" "true" "yes" "on" "strict")) #t)
          ((member lower '("0" "false" "no" "off" "relaxed")) #f)
          (else fallback)))))

;; Look up a key in an association list, returning default when absent.
(define (alist-get alist key default)
  (let ((entry (assq key alist)))
    (if entry
        (cdr entry)
        default)))

;; Return a new association list with key mapped to val (functional update).
(define (alist-set alist key val)
  (let loop ((rest alist) (acc '()) (found? #f))
    (cond
      ((null? rest)
       (let ((final-alist (if found? acc (cons (cons key val) acc))))
         (reverse final-alist)))
      ((eq? (caar rest) key)
       (loop (cdr rest) (cons (cons key val) acc) #t))
      (else
       (loop (cdr rest) (cons (car rest) acc) found?)))))

;; Merge an override alist onto a base alist.
(define (alist-merge base overrides)
  (let loop ((rem overrides) (current base))
    (if (null? rem)
        current
        (let ((pair (car rem)))
          (loop (cdr rem)
                (alist-set current (car pair) (cdr pair)))))))

;; Build a configuration alist enriched with environment variables.
(define (build-runtime-config base-alist)
  (let* ((c1 (alist-set base-alist
                        'profile-name
                        (env-or-default "WMX_PROFILE"
                                        (alist-get base-alist 'profile-name "default"))))
         (c2 (alist-set c1
                        'mount-root
                        (env-or-default "WMX_MOUNT_ROOT"
                                        (alist-get c1 'mount-root "/mnt/webmachine"))))
         (c3 (alist-set c2
                        'rest-cutoff-hour
                        (parse-strict-integer
                         (get-environment-variable "WMX_CUTOFF_HOUR")
                         (alist-get c2 'rest-cutoff-hour 21))))
         (c4 (alist-set c3
                        'rest-cutoff-minute
                        (parse-strict-integer
                         (get-environment-variable "WMX_CUTOFF_MIN")
                         (alist-get c3 'rest-cutoff-minute 37))))
         (c5 (alist-set c4
                        'strict-mode
                        (parse-strict-boolean
                         (get-environment-variable "WMX_STRICT")
                         (alist-get c4 'strict-mode #t)))))
    c5))

;; Validate configuration invariants and return a list of issue strings.
(define (validate-config cfg)
  (let ((issues '())
        (hr (alist-get cfg 'rest-cutoff-hour -1))
        (mn (alist-get cfg 'rest-cutoff-minute -1))
        (root (alist-get cfg 'mount-root ""))
        (depth (alist-get cfg 'max-log-depth 0)))
    (when (or (< hr 0) (> hr 23))
      (set! issues (cons "rest-cutoff-hour must be within 0..23" issues)))
    (when (or (< mn 0) (> mn 59))
      (set! issues (cons "rest-cutoff-minute must be within 0..59" issues)))
    (when (or (not (string? root)) (zero? (string-length root)))
      (set! issues (cons "mount-root must be a non-empty string" issues)))
    (when (or (not (integer? depth)) (< depth 1))
      (set! issues (cons "max-log-depth must be a positive integer" issues)))
    (reverse issues)))

;; Write a Scheme value to a string using a standard string output port.
(define (write-to-string value)
  (let ((out (open-output-string)))
    (write value out)
    (get-output-string out)))

;; Format a single configuration entry as a human-readable line.
(define (format-config-entry pair)
  (string-append "  "
                 (symbol->string (car pair))
                 " = "
                 (write-to-string (cdr pair))))

;; Render the entire configuration alist as a multi-line string.
(define (config->string cfg)
  (let loop ((entries cfg) (lines '("[Configuration]")))
    (if (null? entries)
        (string-join-lines (reverse lines))
        (loop (cdr entries)
              (cons (format-config-entry (car entries)) lines)))))

;; Return current monotonic/epoch seconds as an inexact number.
(define (system-timestamp-seconds)
  (current-second))

;; Return internal jiffy counter for fine-grained timing.
(define (system-jiffies)
  (current-jiffy))

;; Return jiffies per second as a positive number.
(define (system-tick-rate)
  (jiffies-per-second))

;; Compute elapsed seconds between two jiffy readings.
(define (jiffies->elapsed-seconds start-j end-j)
  (let ((rate (system-tick-rate)))
    (if (and (number? rate) (> rate 0))
        (/ (- end-j start-j) rate)
        0.0)))

;; Read all S-expressions from a file path safely; returns '() if missing.
(define (read-sexps-from-file path)
  (if (not (file-exists? path))
      '()
      (call-with-input-file path
        (lambda (port)
          (let loop ((acc '()))
            (let ((datum (read port)))
              (if (eof-object? datum)
                  (reverse acc)
                  (loop (cons datum acc)))))))))

;; Write a list of Scheme datums cleanly to a file path.
(define (write-sexps-to-file path datums)
  (call-with-output-file path
    (lambda (port)
      (for-each (lambda (d)
                  (write d port)
                  (newline port))
                datums))))

;; Inspect command-line arguments and return a structured summary.
(define (inspect-command-line)
  (let ((args (command-line)))
    (list (cons 'program (if (null? args) "" (car args)))
          (cons 'argc (length args))
          (cons 'argv (if (null? args) '() (cdr args))))))

;; Check whether a minutes-since-midnight value has reached a cutoff.
(define (past-daily-cutoff? current-minutes cutoff-hour cutoff-minute)
  (>= current-minutes (+ (* cutoff-hour 60) cutoff-minute)))

;; Convert (hour minute) into minutes since midnight.
(define (hm->minutes hour minute)
  (+ (* hour 60) minute))

;; Format minutes since midnight as HH:MM string.
(define (minutes->hhmm total-mins)
  (let* ((wrapped (modulo (exact (round total-mins)) 1440))
         (h (quotient wrapped 60))
         (m (remainder wrapped 60))
         (hs (number->string h))
         (ms (number->string m)))
    (string-append (if (< h 10) (string-append "0" hs) hs)
                   ":"
                   (if (< m 10) (string-append "0" ms) ms))))

;;; ============================================================================
;;; 2. MATHEMATICAL FUNCTIONS
;;; ============================================================================

;; Clamp number x into closed interval [lo, hi].
(define (clamp x lo hi)
  (cond
    ((< x lo) lo)
    ((> x hi) hi)
    (else x)))

;; Linear interpolation between a and b by parameter t in [0, 1].
(define (lerp a b t)
  (+ a (* t (- b a))))

;; Smooth Hermite interpolation between edge0 and edge1.
(define (smoothstep edge0 edge1 x)
  (let* ((span (- edge1 edge0))
         (t (if (zero? span)
                0.0
                (clamp (/ (- x edge0) span) 0.0 1.0))))
    (* t t (- 3.0 (* 2.0 t)))))

;; Greatest common divisor using Euclidean algorithm on non-negative integers.
(define (gcd-euclid a b)
  (let ((x (abs (inexact->exact a)))
        (y (abs (inexact->exact b))))
    (let loop ((u x) (v y))
      (if (zero? v)
          u
          (loop v (remainder u v))))))

;; Least common multiple for two integers.
(define (lcm-pair a b)
  (let ((x (abs (inexact->exact a)))
        (y (abs (inexact->exact b))))
    (if (or (zero? x) (zero? y))
        0
        (quotient (* x y) (gcd-euclid x y)))))

;; Extended Euclidean algorithm: returns (g x y) such that a*x + b*y = g.
(define (ext-gcd a b)
  (let loop ((old-r a) (r b)
             (old-s 1) (s 0)
             (old-t 0) (t 1))
    (if (zero? r)
        (list (abs old-r)
              (if (< old-r 0) (- old-s) old-s)
              (if (< old-r 0) (- old-t) old-t))
        (let ((q (quotient old-r r)))
          (loop r (- old-r (* q r))
                s (- old-s (* q s))
                t (- old-t (* q t)))))))

;; Modular exponentiation: (base ^ exp) mod m for non-negative exp and m > 0.
(define (mod-pow base exp modulus)
  (cond
    ((= modulus 1) 0)
    ((zero? exp) 1)
    (else
     (let loop ((b (modulo base modulus))
                (e exp)
                (acc 1))
       (cond
         ((zero? e) acc)
         ((odd? e)
          (loop (modulo (* b b) modulus)
                (quotient e 2)
                (modulo (* acc b) modulus)))
         (else
          (loop (modulo (* b b) modulus)
                (quotient e 2)
                acc)))))))

;; Deterministic primality check for small-to-moderate integers.
(define (prime? n)
  (let ((k (inexact->exact n)))
    (cond
      ((< k 2) #f)
      ((= k 2) #t)
      ((even? k) #f)
      (else
       (let loop ((d 3))
         (cond
           ((> (* d d) k) #t)
           ((zero? (remainder k d)) #f)
           (else (loop (+ d 2)))))))))

;; Return the nth prime (1-indexed: (nth-prime 1) => 2).
(define (nth-prime n)
  (if (or (not (integer? n)) (< n 1))
      #f
      (let loop ((candidate 2) (count 0))
        (if (prime? candidate)
            (let ((next-count (+ count 1)))
              (if (= next-count n)
                  candidate
                  (loop (+ candidate 1) next-count)))
            (loop (+ candidate 1) count)))))

;; Tail-recursive Fibonacci sequence generator returning a list of first n terms.
(define (fibonacci-list n)
  (if (<= n 0)
      '()
      (let loop ((i 1) (a 0) (b 1) (acc '()))
        (if (> i n)
            (reverse acc)
            (loop (+ i 1) b (+ a b) (cons a acc))))))

;; Factorial for non-negative integers.
(define (factorial-exact n)
  (let loop ((i n) (acc 1))
    (if (<= i 1)
        acc
        (loop (- i 1) (* acc i)))))

;; Binomial coefficient C(n, k) computed safely without large intermediate blowup.
(define (binomial n k)
  (cond
    ((or (< k 0) (> k n)) 0)
    ((or (zero? k) (= k n)) 1)
    (else
     (let ((r (min k (- n k))))
       (let loop ((i 1) (acc 1))
         (if (> i r)
             acc
             (loop (+ i 1)
                   (quotient (* acc (+ (- n r) i)) i))))))))

;; Arithmetic mean of a non-empty list of real numbers.
(define (mean xs)
  (let loop ((rem xs) (sum 0.0) (cnt 0))
    (if (null? rem)
        (if (zero? cnt) 0.0 (/ sum cnt))
        (loop (cdr rem) (+ sum (car rem)) (+ cnt 1)))))

;; Sample or population variance; (variance xs #t) uses sample denominator (n - 1).
(define (variance xs sample?)
  (let ((n (length xs)))
    (cond
      ((zero? n) 0.0)
      ((and sample? (= n 1)) 0.0)
      (else
       (let* ((mu (mean xs))
              (sq-sum (fold-left (lambda (acc x)
                                   (let ((d (- x mu)))
                                     (+ acc (* d d))))
                                 0.0
                                 xs))
              (denom (if sample? (- n 1) n)))
         (/ sq-sum denom))))))

;; Standard deviation corresponding to variance.
(define (stddev xs sample?)
  (sqrt (variance xs sample?)))

;; Newton-Raphson square root for non-negative real x.
(define (newton-sqrt x)
  (cond
    ((< x 0.0) +nan.0)
    ((zero? x) 0.0)
    (else
     (let ((eps 1e-12))
       (let loop ((guess (max 1.0 (* 0.5 x))))
         (let ((next (* 0.5 (+ guess (/ x guess)))))
           (if (< (abs (- next guess)) (* eps (max 1.0 (abs next))))
               next
               (loop next))))))))

;; Approximate exp(x) using range reduction and Taylor series.
(define (taylor-exp x)
  (let* ((ln2 0.6931471805599453)
         (k (inexact->exact (round (/ x ln2))))
         (r (- x (* k ln2))))
    (let loop ((term 1.0) (sum 1.0) (n 1))
      (if (or (> n 40) (< (abs term) 1e-16))
          (* sum (expt 2.0 k))
          (let ((next-term (/ (* term r) n)))
            (loop next-term (+ sum next-term) (+ n 1)))))))

;; Approximate sin(x) in radians using argument reduction into [-pi, pi].
(define (taylor-sin x)
  (let* ((pi 3.141592653589793)
         (two-pi (* 2.0 pi))
         (wrapped (- x
                     (* two-pi
                        (floor (/ (+ x pi) two-pi)))))
         (x2 (* wrapped wrapped)))
    (let loop ((term wrapped) (sum wrapped) (n 1))
      (if (or (> n 25) (< (abs term) 1e-16))
          sum
          (let* ((denom (* (* 2 n) (+ (* 2 n) 1)))
                 (next-term (- (/ (* term x2) denom))))
            (loop next-term (+ sum next-term) (+ n 1)))))))

;; Approximate cos(x) using phase shift sin(pi/2 - x).
(define (taylor-cos x)
  (let ((half-pi 1.5707963267948966))
    (taylor-sin (- half-pi x))))

;; Euclidean distance between two 2D points (x1 . y1) and (x2 . y2).
(define (dist-2d p1 p2)
  (let ((dx (- (car p2) (car p1)))
        (dy (- (cdr p2) (cdr p1))))
    (sqrt (+ (* dx dx) (* dy dy)))))

;; Dot product of two numeric lists of equal length.
(define (dot-product v1 v2)
  (let loop ((a v1) (b v2) (acc 0))
    (if (or (null? a) (null? b))
        acc
        (loop (cdr a) (cdr b) (+ acc (* (car a) (car b)))))))

;; Convert an integer to binary or hexadecimal text.
(define (integer->binary-string n)
  (if (integer? n)
      (number->string n 2)
      (error "integer->binary-string expects an integer" n)))

(define (integer->hex-string n)
  (if (integer? n)
      (number->string n 16)
      (error "integer->hex-string expects an integer" n)))

;; Parse binary or hexadecimal text; return #f when the text is invalid.
(define (binary-string->integer str)
  (if (string? str) (string->number str 2) #f))

(define (hex-string->integer str)
  (if (string? str) (string->number str 16) #f))

;;; ============================================================================
;;; 3. LIST AND SEQUENCE PROCESSING
;;; ============================================================================

;; Left fold over one list: (fold-left proc init lst).
(define (fold-left proc init lst)
  (let loop ((rem lst) (acc init))
    (if (null? rem)
        acc
        (loop (cdr rem) (proc acc (car rem))))))

;; Right fold over one list: (fold-right proc init lst).
(define (fold-right proc init lst)
  (if (null? lst)
      init
      (proc (car lst) (fold-right proc init (cdr lst)))))

;; Keep elements satisfying pred, preserving order.
(define (keep-matching pred lst)
  (fold-left (lambda (acc x)
               (if (pred x) (cons x acc) acc))
             '()
             (reverse lst)))

;; Partition list into two lists: (matching . non-matching).
(define (partition-by pred lst)
  (let loop ((rem lst) (yes '()) (no '()))
    (cond
      ((null? rem)
       (cons (reverse yes) (reverse no)))
      ((pred (car rem))
       (loop (cdr rem) (cons (car rem) yes) no))
      (else
       (loop (cdr rem) yes (cons (car rem) no))))))

;; Take first n elements of lst (or fewer if list is shorter).
(define (take-prefix lst n)
  (let loop ((rem lst) (k n) (acc '()))
    (if (or (<= k 0) (null? rem))
        (reverse acc)
        (loop (cdr rem) (- k 1) (cons (car rem) acc)))))

;; Drop first n elements of lst (or return '() if list is shorter).
(define (drop-prefix lst n)
  (let loop ((rem lst) (k n))
    (if (or (<= k 0) (null? rem))
        rem
        (loop (cdr rem) (- k 1)))))

;; Split list into chunks of positive size chunk-size.
(define (chunk-list lst chunk-size)
  (if (<= chunk-size 0)
      '()
      (let loop ((rem lst) (chunks '()))
        (if (null? rem)
            (reverse chunks)
            (loop (drop-prefix rem chunk-size)
                  (cons (take-prefix rem chunk-size) chunks))))))

;; Flatten nested lists one level deep.
(define (flatten-once lst)
  (fold-left (lambda (acc item)
               (if (list? item)
                   (append acc item)
                   (append acc (list item))))
             '()
             lst))

;; Flatten arbitrarily nested proper lists.
(define (flatten-deep tree)
  (cond
    ((null? tree) '())
    ((pair? tree)
     (append (flatten-deep (car tree))
             (flatten-deep (cdr tree))))
    (else (list tree))))

;; Remove duplicate elements using predicate eq-pred, preserving first occurrence.
(define (dedup-by eq-pred lst)
  (define (present? item items)
    (cond
      ((null? items) #f)
      ((eq-pred item (car items)) #t)
      (else (present? item (cdr items)))))
  (let loop ((rem lst) (seen '()))
    (cond
      ((null? rem) (reverse seen))
      ((present? (car rem) seen)
       (loop (cdr rem) seen))
      (else
       (loop (cdr rem) (cons (car rem) seen))))))

;; Zip two lists into pairs up to the shorter length.
(define (zip-lists a b)
  (let loop ((xs a) (ys b) (acc '()))
    (if (or (null? xs) (null? ys))
        (reverse acc)
        (loop (cdr xs) (cdr ys) (cons (cons (car xs) (car ys)) acc)))))

;; Unzip a list of pairs into (list-of-cars . list-of-cdrs).
(define (unzip-pairs pairs)
  (let loop ((rem pairs) (lefts '()) (rights '()))
    (if (null? rem)
        (cons (reverse lefts) (reverse rights))
        (let ((p (car rem)))
          (loop (cdr rem)
                (cons (car p) lefts)
                (cons (cdr p) rights))))))

;; Generate integer range [start, end) with step (defaults to 1).
(define (range-step start end . maybe-step)
  (let ((step (if (null? maybe-step) 1 (car maybe-step))))
    (cond
      ((zero? step) '())
      ((and (> step 0) (>= start end)) '())
      ((and (< step 0) (<= start end)) '())
      (else
       (let loop ((cur start) (acc '()))
         (if (if (> step 0) (>= cur end) (<= cur end))
             (reverse acc)
             (loop (+ cur step) (cons cur acc))))))))

;; Insertion sort over a list using comparator less? (e.g., < or string<?).
(define (insertion-sort less? lst)
  (define (insert x sorted)
    (cond
      ((null? sorted) (list x))
      ((less? x (car sorted)) (cons x sorted))
      (else (cons (car sorted) (insert x (cdr sorted))))))
  (fold-left (lambda (acc item) (insert item acc)) '() lst))

;; Merge two sorted lists according to comparator less?.
(define (merge-sorted less? a b)
  (cond
    ((null? a) b)
    ((null? b) a)
    ((less? (car a) (car b))
     (cons (car a) (merge-sorted less? (cdr a) b)))
    (else
     (cons (car b) (merge-sorted less? a (cdr b))))))

;; Merge sort over a list using comparator less?.
(define (merge-sort less? lst)
  (let ((n (length lst)))
    (if (<= n 1)
        lst
        (let ((mid (quotient n 2)))
          (merge-sorted less?
                        (merge-sort less? (take-prefix lst mid))
                        (merge-sort less? (drop-prefix lst mid)))))))

;; Find first element matching pred, or #f if none found.
(define (find-first pred lst)
  (cond
    ((null? lst) #f)
    ((pred (car lst)) (car lst))
    (else (find-first pred (cdr lst)))))

;; Count how many elements satisfy pred.
(define (count-matching pred lst)
  (fold-left (lambda (cnt x) (if (pred x) (+ cnt 1) cnt)) 0 lst))

;; Group items into an alist of (key . list-of-items) by key-fn.
(define (group-by-key key-fn lst)
  (let loop ((rem lst) (groups '()))
    (if (null? rem)
        (map (lambda (g) (cons (car g) (reverse (cdr g))))
             (reverse groups))
        (let* ((item (car rem))
               (k (key-fn item))
               (existing (assoc k groups)))
          (if existing
              (loop (cdr rem)
                    (alist-set groups k (cons item (cdr existing))))
              (loop (cdr rem)
                    (cons (list k item) groups)))))))

;; Vector sum helper using vector-length and vector-ref.
(define (vector-sum vec)
  (let ((len (vector-length vec)))
    (let loop ((i 0) (acc 0))
      (if (>= i len)
          acc
          (loop (+ i 1) (+ acc (vector-ref vec i)))))))

;;; ============================================================================
;;; 4. STRING AND TEXT PROCESSING
;;; ============================================================================

;; Join a list of strings with a separator string.
(define (string-join-with sep parts)
  (cond
    ((null? parts) "")
    ((null? (cdr parts)) (car parts))
    (else
     (let loop ((rem (cdr parts)) (acc (car parts)))
       (if (null? rem)
           acc
           (loop (cdr rem) (string-append acc sep (car rem))))))))

;; Join a list of lines using newline #\newline.
(define (string-join-lines lines)
  (string-join-with (string #\newline) lines))

;; Split string str on delimiter character ch.
(define (string-split-char str ch)
  (let ((len (string-length str)))
    (let loop ((i 0) (start 0) (acc '()))
      (cond
        ((= i len)
         (reverse (cons (substring str start len) acc)))
        ((char=? (string-ref str i) ch)
         (loop (+ i 1)
               (+ i 1)
               (cons (substring str start i) acc)))
        (else
         (loop (+ i 1) start acc))))))

;; Predicate for whitespace characters.
(define (whitespace-char? c)
  (or (char=? c #\space)
      (char=? c #\tab)
      (char=? c #\newline)
      (char=? c #\return)))

;; Trim leading and trailing whitespace from str.
(define (string-trim-both str)
  (let ((len (string-length str)))
    (let find-left ((i 0))
      (cond
        ((>= i len) "")
        ((not (whitespace-char? (string-ref str i)))
         (let find-right ((j (- len 1)))
           (cond
             ((< j i) "")
             ((not (whitespace-char? (string-ref str j)))
              (substring str i (+ j 1)))
             (else (find-right (- j 1))))))
        (else (find-left (+ i 1)))))))

;; Convert all characters in a string to lowercase.
(define (string-downcase str)
  (let* ((len (string-length str))
         (out (make-string len)))
    (let loop ((i 0))
      (if (>= i len)
          out
          (begin
            (string-set! out i (char-downcase (string-ref str i)))
            (loop (+ i 1)))))))

;; Convert all characters in a string to uppercase.
(define (string-upcase str)
  (let* ((len (string-length str))
         (out (make-string len)))
    (let loop ((i 0))
      (if (>= i len)
          out
          (begin
            (string-set! out i (char-upcase (string-ref str i)))
            (loop (+ i 1)))))))

;; Check whether prefix is a prefix of str.
(define (string-starts-with? str prefix)
  (let ((s-len (string-length str))
        (p-len (string-length prefix)))
    (and (<= p-len s-len)
         (string=? (substring str 0 p-len) prefix))))

;; Check whether suffix is a suffix of str.
(define (string-ends-with? str suffix)
  (let ((s-len (string-length str))
        (x-len (string-length suffix)))
    (and (<= x-len s-len)
         (string=? (substring str (- s-len x-len) s-len) suffix))))

;; Find index of first occurrence of sub in str starting from start-idx, or #f.
(define (string-index-of str sub . maybe-start)
  (let ((start (if (null? maybe-start) 0 (car maybe-start)))
        (s-len (string-length str))
        (p-len (string-length sub)))
    (cond
      ((zero? p-len) (if (<= start s-len) start #f))
      ((> p-len s-len) #f)
      (else
       (let loop ((i start))
         (cond
           ((> (+ i p-len) s-len) #f)
           ((string=? (substring str i (+ i p-len)) sub) i)
           (else (loop (+ i 1)))))))))

;; Check if str contains substring sub.
(define (string-contains-sub? str sub)
  (and (string-index-of str sub) #t))

;; Replace all non-overlapping occurrences of old-sub with new-sub in str.
(define (string-replace-all str old-sub new-sub)
  (let ((old-len (string-length old-sub))
        (s-len (string-length str)))
    (if (zero? old-len)
        str
        (let loop ((pos 0) (parts '()))
          (let ((idx (string-index-of str old-sub pos)))
            (if (not idx)
                (string-join-with ""
                                  (reverse (cons (substring str pos s-len) parts)))
                (loop (+ idx old-len)
                      (cons new-sub
                            (cons (substring str pos idx) parts)))))))))

;; Pad str on the left with pad-char to reach target-len.
(define (string-pad-left str target-len pad-char)
  (let ((len (string-length str)))
    (if (>= len target-len)
        str
        (string-append (make-string (- target-len len) pad-char) str))))

;; Pad str on the right with pad-char to reach target-len.
(define (string-pad-right str target-len pad-char)
  (let ((len (string-length str)))
    (if (>= len target-len)
        str
        (string-append str (make-string (- target-len len) pad-char)))))

;; Wrap text to at most width characters per line (greedy word break).
(define (wrap-text text width)
  (if (<= width 1)
      (list text)
      (let ((words (filter-non-empty-strings
                    (string-split-char text #\space))))
        (let loop ((rem words) (lines '()) (cur ""))
          (cond
            ((null? rem)
             (reverse (if (string=? cur "") lines (cons cur lines))))
            ((string=? cur "")
             (loop (cdr rem) lines (car rem)))
            (else
             (let ((candidate (string-append cur " " (car rem))))
               (if (<= (string-length candidate) width)
                   (loop (cdr rem) lines candidate)
                   (loop (cdr rem) (cons cur lines) (car rem))))))))))

;; Helper filtering out empty strings.
(define (filter-non-empty-strings strs)
  (keep-matching (lambda (s) (> (string-length s) 0)) strs))

;; Parse simple key=value lines into an alist, ignoring blank and # lines.
(define (parse-kv-lines raw-text)
  (let ((lines (string-split-char raw-text #\newline)))
    (let loop ((rem lines) (acc '()))
      (if (null? rem)
          (reverse acc)
          (let* ((trimmed (string-trim-both (car rem)))
                 (eq-pos (string-index-of trimmed "=")))
            (cond
              ((or (string=? trimmed "")
                   (string-starts-with? trimmed "#")
                   (not eq-pos))
               (loop (cdr rem) acc))
              (else
               (let ((k (string-trim-both (substring trimmed 0 eq-pos)))
                     (v (string-trim-both
                         (substring trimmed (+ eq-pos 1) (string-length trimmed)))))
                 (loop (cdr rem) (cons (cons k v) acc))))))))))

;; Escape double quotes and backslashes for compact single-line output.
(define (escape-quotes str)
  (string-replace-all (string-replace-all str "\\" "\\\\") "\"" "\\\""))

;; Format a key-value pair as JSON-like string literal entry.
(define (kv-pair->json-field pair)
  (string-append "\""
                 (escape-quotes (car pair))
                 "\": \""
                 (escape-quotes (cdr pair))
                 "\""))

;; Render a list of (string . string) pairs as a flat JSON object string.
(define (alist->flat-json pairs)
  (string-append "{"
                 (string-join-with ", " (map kv-pair->json-field pairs))
                 "}"))

;;; ============================================================================
;;; 5. DIAGNOSTICS AND LOGGING
;;; ============================================================================

;; Log levels ranked from 0 (TRACE) to 4 (FATAL).
(define (log-level->rank level)
  (case level
    ((trace) 0)
    ((debug) 1)
    ((info)  2)
    ((warn)  3)
    ((error) 4)
    ((fatal) 5)
    (else    2)))

;; Log level symbolic label in uppercase.
(define (log-level->label level)
  (case level
    ((trace) "TRACE")
    ((debug) "DEBUG")
    ((info)  "INFO")
    ((warn)  "WARN")
    ((error) "ERROR")
    ((fatal) "FATAL")
    (else    "INFO")))

;; Active minimum log level parameter.
(define *min-log-level*
  (make-parameter 'info))

;; Ring buffer storage for recent diagnostic records (newest first).
(define *log-ring*
  (make-parameter '()))

;; Construct a structured log record: (timestamp level subsystem message context).
(define (make-log-entry level subsystem message context)
  (list (cons 'ts (system-timestamp-seconds))
        (cons 'level level)
        (cons 'subsystem subsystem)
        (cons 'message message)
        (cons 'context context)))

;; Format a log entry into a crisp, single-line diagnostic string.
(define (format-log-entry entry)
  (let ((ts (alist-get entry 'ts 0.0))
        (lvl (log-level->label (alist-get entry 'level 'info)))
        (sub (alist-get entry 'subsystem "core"))
        (msg (alist-get entry 'message ""))
        (ctx (alist-get entry 'context '())))
    (string-append "["
                   (number->string ts)
                   "] ["
                   (string-pad-right lvl 5 #\space)
                   "] <"
                   sub
                   "> "
                   msg
                   (if (null? ctx)
                       ""
                       (string-append " | ctx="
                                      (write-to-string ctx))))))

;; Emit a log entry if level meets *min-log-level*, recording and printing it.
(define (emit-log level subsystem message . maybe-ctx)
  (let ((ctx (if (null? maybe-ctx) '() (car maybe-ctx)))
        (entry-rank (log-level->rank level))
        (min-rank (log-level->rank (*min-log-level*))))
    (when (>= entry-rank min-rank)
      (let* ((entry (make-log-entry level subsystem message ctx))
             (cap (alist-get (*active-config*) 'max-log-depth 64))
             (next-ring (take-prefix (cons entry (*log-ring*)) cap)))
        (*log-ring* next-ring)
        (display (format-log-entry entry))
        (newline)))))

;; Convenience wrappers for standard severity levels.
(define (log-trace sub msg . ctx) (emit-log 'trace sub msg ctx))
(define (log-debug sub msg . ctx) (emit-log 'debug sub msg ctx))
(define (log-info  sub msg . ctx) (emit-log 'info  sub msg ctx))
(define (log-warn  sub msg . ctx) (emit-log 'warn  sub msg ctx))
(define (log-error sub msg . ctx) (emit-log 'error sub msg ctx))
(define (log-fatal sub msg . ctx) (emit-log 'fatal sub msg ctx))

;; Clear stored log entries.
(define (clear-log-buffer!)
  (*log-ring* '()))

;; Return stored log entries in chronological order (oldest first).
(define (recent-logs-chronological)
  (reverse (*log-ring*)))

;; Filter stored log entries by exact level symbol.
(define (logs-with-level level)
  (keep-matching (lambda (entry)
                   (eq? (alist-get entry 'level #f) level))
                 (recent-logs-chronological)))

;; Run thunk while measuring wall/jiffy time; returns (result . elapsed-sec).
(define (measure-thunk thunk)
  (let* ((t0 (system-jiffies))
         (res (thunk))
         (t1 (system-jiffies))
         (dt (jiffies->elapsed-seconds t0 t1)))
    (cons res dt)))

;; Diagnostic health report summarizing system, config, and log counts.
(define (diagnostic-health-report)
  (let* ((cfg (*active-config*))
         (issues (validate-config cfg))
         (logs (recent-logs-chronological))
         (err-count (length (logs-with-level 'error)))
         (warn-count (length (logs-with-level 'warn))))
    (list (cons 'healthy? (and (null? issues) (zero? err-count)))
          (cons 'config-issues issues)
          (cons 'total-logs (length logs))
          (cons 'warn-count warn-count)
          (cons 'error-count err-count)
          (cons 'tick-rate (system-tick-rate)))))

;; Guarded execution helper using with-exception-handler and call-with-current-continuation.
(define (try-eval-safe thunk fallback-value)
  (call-with-current-continuation
   (lambda (escape)
     (with-exception-handler
      (lambda (err)
        (log-warn "guard" "caught exception during guarded evaluation" err)
        (escape fallback-value))
      thunk))))

;; Assert a condition; if false, log error and raise structured error object.
(define (assert-invariant cond-expr label)
  (if cond-expr
      #t
      (begin
        (log-error "invariant" (string-append "failed: " label))
        (error (string-append "Invariant violation: " label)))))

;;; ============================================================================
;;; 6. TESTS AND DEMONSTRATIONS
;;; ============================================================================

;; Minimal self-contained test runner state: (passed . failed).
(define *test-counters*
  (make-parameter (cons 0 0)))

;; Reset test counters before running a test suite.
(define (reset-test-counters!)
  (*test-counters* (cons 0 0)))

;; Record a pass or fail assertion.
(define (check-true name expr)
  (let ((c (*test-counters*)))
    (if expr
        (begin
          (*test-counters* (cons (+ (car c) 1) (cdr c)))
          #t)
        (begin
          (*test-counters* (cons (car c) (+ (cdr c) 1)))
          (display "FAIL: ")
          (display name)
          (newline)
          #f))))

;; Check equality between expected and actual using equal?.
(define (check-equal name actual expected)
  (let ((ok? (equal? actual expected)))
    (when (not ok?)
      (display "  expected: ") (write expected) (newline)
      (display "  actual:   ") (write actual) (newline))
    (check-true name ok?)))

;; Check floating-point closeness within tolerance eps.
(define (check-approx name actual expected eps)
  (check-true name
              (and (number? actual)
                   (not (nan? actual))
                   (<= (abs (- actual expected)) eps))))

;; Run unit tests for Section 1: System utilities and configuration.
(define (run-tests-system)
  (let* ((base *default-config*)
         (updated (alist-set base 'rest-cutoff-hour 22))
         (bad (alist-set base 'rest-cutoff-hour 99)))
    (check-equal "sys-alist-get-present"
                 (alist-get base 'profile-name "")
                 "bento-serious")
    (check-equal "sys-alist-get-missing"
                 (alist-get base 'nonexistent 'fallback)
                 'fallback)
    (check-equal "sys-alist-set-update"
                 (alist-get updated 'rest-cutoff-hour 0)
                 22)
    (check-true "sys-validate-valid-config"
                (null? (validate-config base)))
    (check-true "sys-validate-bad-config"
                (not (null? (validate-config bad))))
    (check-equal "sys-hm->minutes"
                 (hm->minutes 21 37)
                 1297)
    (check-equal "sys-minutes->hhmm"
                 (minutes->hhmm 1297)
                 "21:37")
    (check-true "sys-past-cutoff-true"
                (past-daily-cutoff? 1300 21 37))
    (check-true "sys-past-cutoff-false"
                (not (past-daily-cutoff? 1200 21 37)))
    (check-equal "sys-parse-int-valid"
                 (parse-strict-integer "42" 0)
                 42)
    (check-equal "sys-parse-int-invalid"
                 (parse-strict-integer "abc" -1)
                 -1)
    (check-equal "sys-parse-bool-true"
                 (parse-strict-boolean "true" #f)
                 #t)
    (check-equal "sys-parse-bool-false"
                 (parse-strict-boolean "0" #t)
                 #f)))

;; Run unit tests for Section 2: Mathematical functions.
(define (run-tests-math)
  (check-equal "math-clamp-low" (clamp -5 0 10) 0)
  (check-equal "math-clamp-high" (clamp 15 0 10) 10)
  (check-equal "math-clamp-mid" (clamp 4 0 10) 4)
  (check-approx "math-lerp" (lerp 10.0 20.0 0.25) 12.5 1e-9)
  (check-approx "math-smoothstep-mid" (smoothstep 0.0 10.0 5.0) 0.5 1e-9)
  (check-equal "math-gcd" (gcd-euclid 48 18) 6)
  (check-equal "math-lcm" (lcm-pair 12 18) 36)
  (check-equal "math-mod-pow" (mod-pow 3 13 7) 3)
  (check-true "math-prime-2" (prime? 2))
  (check-true "math-prime-29" (prime? 29))
  (check-true "math-prime-nonprime" (not (prime? 21)))
  (check-equal "math-nth-prime-5" (nth-prime 5) 11)
  (check-equal "math-fib-6" (fibonacci-list 6) '(0 1 1 2 3 5))
  (check-equal "math-factorial-5" (factorial-exact 5) 120)
  (check-equal "math-binomial-5-2" (binomial 5 2) 10)
  (check-approx "math-mean" (mean '(2.0 4.0 6.0)) 4.0 1e-9)
  (check-approx "math-newton-sqrt" (newton-sqrt 81.0) 9.0 1e-9)
  (check-approx "math-taylor-exp" (taylor-exp 1.0) 2.718281828459045 1e-7)
  (check-approx "math-taylor-sin" (taylor-sin 0.0) 0.0 1e-9)
  (check-approx "math-taylor-cos" (taylor-cos 0.0) 1.0 1e-9)
  (check-equal "math-dot" (dot-product '(1 2 3) '(4 5 6)) 32)
  (check-equal "math-integer-to-binary" (integer->binary-string 42) "101010")
  (check-equal "math-integer-to-hex" (integer->hex-string 42) "2a")
  (check-equal "math-binary-to-integer" (binary-string->integer "101010") 42)
  (check-equal "math-hex-to-integer" (hex-string->integer "2a") 42)
  (check-equal "math-invalid-binary" (binary-string->integer "102") #f)
  (check-equal "math-invalid-hex" (hex-string->integer "xyz") #f))

;; Run unit tests for Section 3: List and sequence processing.
(define (run-tests-lists)
  (check-equal "list-fold-left-sub"
               (fold-left - 10 '(1 2 3))
               4)
  (check-equal "list-fold-right-sub"
               (fold-right - 0 '(1 2 3))
               2)
  (check-equal "list-keep-even"
               (keep-matching even? '(1 2 3 4 5 6))
               '(2 4 6))
  (check-equal "list-partition"
               (partition-by (lambda (x) (> x 3)) '(1 2 3 4 5))
               '((4 5) . (1 2 3)))
  (check-equal "list-take"
               (take-prefix '(a b c d) 2)
               '(a b))
  (check-equal "list-drop"
               (drop-prefix '(a b c d) 2)
               '(c d))
  (check-equal "list-chunk"
               (chunk-list '(1 2 3 4 5) 2)
               '((1 2) (3 4) (5)))
  (check-equal "list-flatten-deep"
               (flatten-deep '(1 (2 (3 4)) 5))
               '(1 2 3 4 5))
  (check-equal "list-dedup"
               (dedup-by equal? '(1 2 1 3 2 4))
               '(1 2 3 4))
  (check-equal "list-zip"
               (zip-lists '(a b c) '(1 2))
               '((a . 1) (b . 2)))
  (check-equal "list-range"
               (range-step 0 10 3)
               '(0 3 6 9))
  (check-equal "list-merge-sort"
               (merge-sort < '(5 2 9 1 5 6))
               '(1 2 5 5 6 9))
  (check-equal "list-count-matching"
               (count-matching odd? '(1 2 3 4 5))
               3)
  (check-equal "list-vector-sum"
               (vector-sum '#(10 20 30))
               60))

;; Run unit tests for Section 4: String and text processing.
(define (run-tests-strings)
  (check-equal "str-join"
               (string-join-with "-" '("a" "b" "c"))
               "a-b-c")
  (check-equal "str-split"
               (string-split-char "x,y,z" #\,)
               '("x" "y" "z"))
  (check-equal "str-trim"
               (string-trim-both "  \t hello world \n ")
               "hello world")
  (check-equal "str-starts-with"
               (string-starts-with? "thinkpad-john" "thinkpad")
               #t)
  (check-equal "str-ends-with"
               (string-ends-with? "mountnum.rs" ".rs")
               #t)
  (check-equal "str-index-of"
               (string-index-of "bento-serious-bento" "serious")
               6)
  (check-equal "str-replace-all"
               (string-replace-all "a-b-a-b" "a" "X")
               "X-b-X-b")
  (check-equal "str-pad-left"
               (string-pad-left "7" 3 #\0)
               "007")
  (check-equal "str-wrap"
               (wrap-text "one two three four" 8)
               '("one two" "three" "four"))
  (check-equal "str-parse-kv"
               (parse-kv-lines "# comment\nmode = strict\n\nrole = caretaker\n")
               '(("mode" . "strict") ("role" . "caretaker")))
  (check-equal "str-flat-json"
               (alist->flat-json '(("key" . "val")))
               "{\"key\": \"val\"}"))

;; Run unit tests for Section 5: Diagnostics and logging.
(define (run-tests-diagnostics)
  (clear-log-buffer!)
  (parameterize ((*min-log-level* 'info))
    (log-debug "diag" "filtered debug message")
    (log-info  "diag" "visible info message")
    (log-warn  "diag" "visible warn message")
    (let ((entries (recent-logs-chronological)))
      (check-equal "diag-filtered-count" (length entries) 2)
      (check-equal "diag-first-level"
                   (alist-get (car entries) 'level #f)
                   'info)
      (check-equal "diag-warn-count"
                   (length (logs-with-level 'warn))
                   1)))
  (let ((timed (measure-thunk (lambda () (+ 10 20)))))
    (check-equal "diag-measure-result" (car timed) 30)
    (check-true "diag-measure-nonneg" (>= (cdr timed) 0.0)))
  (let ((guarded (try-eval-safe (lambda () (error "boom")) 'recovered)))
    (check-equal "diag-try-eval-recovered" guarded 'recovered)))

;; Run full test suite and print summary report.
(define (run-all-tests!)
  (reset-test-counters!)
  (run-tests-system)
  (run-tests-math)
  (run-tests-lists)
  (run-tests-strings)
  (run-tests-diagnostics)
  (let* ((c (*test-counters*))
         (passed (car c))
         (failed (cdr c)))
    (display "=== Test Summary: ")
    (display passed)
    (display " passed, ")
    (display failed)
    (display " failed ===")
    (newline)
    (zero? failed)))

;; Interactive / scripted demonstration showcasing all modules in action.
(define (run-demonstration!)
  (display "============================================================")
  (newline)
  (display "The Web Machine X v0.4 — SCHEME CORE DEMONSTRATION")
  (newline)
  (display "============================================================")
  (newline)

  (let ((cfg (build-runtime-config *default-config*)))
    (*active-config* cfg)
    (display (config->string cfg))
    (newline)
    (newline))

  (log-info "demo" "Starting mathematical & sequence checks")
  (let* ((fibs (fibonacci-list 10))
         (sorted-fibs (merge-sort > fibs))
         (avg (mean fibs))
         (sd (stddev fibs #t)))
    (display "Fibonacci (first 10): ") (write fibs) (newline)
    (display "Descending order:     ") (write sorted-fibs) (newline)
    (display "Mean: ") (display avg)
    (display " | Sample StdDev: ") (display sd) (newline)
    (display "GCD(84, 126): ") (display (gcd-euclid 84 126))
    (display " | 5th Prime: ") (display (nth-prime 5)) (newline)
    (display "42 in binary: ") (display (integer->binary-string 42))
    (display " | 42 in hexadecimal: ") (display (integer->hex-string 42)) (newline)
    (newline))

  (let* ((sample-text "Serious matte-black bento box discipline for focused work.")
         (wrapped (wrap-text sample-text 22))
         (kv (parse-kv-lines "machine = John\ndesign = bento-box\nstatus = active")))
    (display "Wrapped text:") (newline)
    (for-each (lambda (line)
                (display "  ") (display line) (newline))
              wrapped)
    (display "JSON summary: ")
    (display (alist->flat-json kv))
    (newline)
    (newline))

  (let ((ok? (run-all-tests!)))
    (log-info "demo" "Test run finished" (list (cons 'all-passed ok?)))
    (display "Health report: ")
    (write (diagnostic-health-report))
    (newline)
    ok?))

;; Entry point: runs demonstration when executed directly.
(run-demonstration!)
