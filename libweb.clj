(ns wmx.core
  (:require [clojure.string :as str]))

;; ============================================================
;; THE WEB MACHINE X
;; CLOJURE SYSTEM MODULE
;; Developer: Exanumetric
;; ============================================================

;; ------------------------------------------------------------
;; 1. PROJECT CONFIGURATION
;; ------------------------------------------------------------

(def project-name "The Web Machine X")
(def project-version "v0.3")
(def developer "Exanumetric")

(def languages
  ["HTML" "CSS" "JavaScript" "TypeScript"
   "BASIC" "Perl" "OCaml" "Racket"
   "Haxe" "EJS" "Zsh" "D" "Crystal"
   "Clojure"])

;; ------------------------------------------------------------
;; 2. POLYMORPHISM USING PROTOCOLS
;; ------------------------------------------------------------

(defprotocol WMXComponent
  (component-name [component])
  (execute [component]))

(defrecord WMXCore []
  WMXComponent
  (component-name [_] "WMX Core")
  (execute [_] "Core subsystem initialized."))

(defrecord WMXMemory []
  WMXComponent
  (component-name [_] "WMX Memory")
  (execute [_] "Memory subsystem initialized."))

(defrecord WMXNetwork []
  WMXComponent
  (component-name [_] "WMX Network")
  (execute [_] "Network subsystem initialized."))

;; ------------------------------------------------------------
;; 3. ENCAPSULATION-STYLE DATA MANAGEMENT
;; ------------------------------------------------------------

(defn create-registry []
  {:languages []})

(defn add-language [registry language]
  (if (some #{language} (:languages registry))
    registry
    (update registry :languages conj language)))

(defn registry-count [registry]
  (count (:languages registry)))

;; ------------------------------------------------------------
;; 4. BINARY CONVERSION
;; ------------------------------------------------------------

(defn to-binary [number]
  (Long/toBinaryString (long number)))

;; ------------------------------------------------------------
;; 5. HEXADECIMAL CONVERSION
;; ------------------------------------------------------------

(defn to-hexadecimal [number]
  (str/upper-case
    (Long/toHexString (long number))))

;; ------------------------------------------------------------
;; 6. HIGHER-ORDER FUNCTIONS
;; ------------------------------------------------------------

(defn square [number]
  (* number number))

(defn process-values [values function]
  (map function values))

;; ------------------------------------------------------------
;; 7. RECURSION
;; ------------------------------------------------------------

(defn factorial [number]
  (if (<= number 1)
    1
    (* number (factorial (dec number)))))

;; ------------------------------------------------------------
;; 8. LINEAR SEARCH O(n)
;; ------------------------------------------------------------

(defn linear-search [values target]
  (first
    (keep-indexed
      (fn [index value]
        (when (= value target)
          index))
      values)))

;; ------------------------------------------------------------
;; 9. BINARY SEARCH O(log n)
;; ------------------------------------------------------------

(defn binary-search [values target]
  (loop [low 0
         high (dec (count values))]

    (if (> low high)
      nil
      (let [middle (quot (+ low high) 2)
            value (nth values middle)]

        (cond
          (= value target) middle
          (< value target)
            (recur (inc middle) high)
          :else
            (recur low (dec middle)))))))

;; ------------------------------------------------------------
;; 10. IMMUTABLE DATA
;; ------------------------------------------------------------

(def system-information
  {:name project-name
   :version project-version
   :developer developer
   :language "Clojure"
   :status "Operational"})

;; ------------------------------------------------------------
;; 11. MAIN PROGRAM
;; ------------------------------------------------------------

(defn main []
  (println "================================")
  (println project-name project-version)
  (println "CLOJURE SYSTEM MODULE")
  (println "================================")

  ;; Polymorphism
  (println "\n[1] POLYMORPHISM")

  (let [components
        [(->WMXCore)
         (->WMXMemory)
         (->WMXNetwork)]]

    (doseq [component components]
      (println
        (component-name component)
        ":"
        (execute component))))

  ;; Registry
  (println "\n[2] LANGUAGE REGISTRY")

  (let [registry
        (reduce add-language
                (create-registry)
                languages)]

    (doseq [[index language]
            (map-indexed vector
                         (:languages registry))]

      (println (inc index) "." language))

    (println "Total:" (registry-count registry)))

  ;; Binary
  (println "\n[3] BINARY")

  (println "Decimal: 42")
  (println "Binary:" (to-binary 42))

  ;; Hexadecimal
  (println "\n[4] HEXADECIMAL")

  (println "Hexadecimal:"
           (str "0x" (to-hexadecimal 42)))

  ;; Higher-order functions
  (println "\n[5] HIGHER-ORDER FUNCTIONS")

  (println
    (process-values [1 2 3 4 5] square))

  ;; Recursion
  (println "\n[6] RECURSION")

  (println "Factorial 5:" (factorial 5))

  ;; Search
  (println "\n[7] ALGORITHM COMPLEXITY")

  (let [values [10 20 30 40 50 60 70 80]]

    (println "Linear search:"
             (linear-search values 60))

    (println "Binary search:"
             (binary-search values 60)))

  ;; Project information
  (println "\n[8] PROJECT INFORMATION")

  (println system-information)

  (println "\nLinear search: O(n)")
  (println "Binary search: O(log n)")
  (println "Factorial: O(n)")

  (println "\n================================")
  (println "WMX CLOJURE MODULE COMPLETED")
  (println "================================"))

(main)
