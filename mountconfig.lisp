;;;; ============================================
;;;; THE WEB MACHINE X
;;;; Lisp OOP Architecture Module
;;;; Version: v0.3 
;;;; ============================================

(defpackage :wmx-oop
  (:use :cl)
  (:export
   :shape
   :circle
   :rectangle
   :shape-name
   :shape-color
   :shape-area
   :describe-shape
   :shape-type
   :*shape-types*
   :valid-shape-type-p
   :make-shape-type-index))

(in-package :wmx-oop)


;;;; ============================================
;;;; 1. ENUMERATION
;;;; ============================================

(defconstant +shape-types+
  '(:circle :rectangle :triangle :polygon))

(defun shape-type (type)
  (if (member type +shape-types+)
      type
      (error "Invalid shape enumeration: ~A" type)))

(defun valid-shape-type-p (type)
  (not (null (member type +shape-types+))))

;; Optional indexed enumeration lookup.
(defun make-shape-type-index ()
  (let ((index (make-hash-table :test #'eq)))
    (loop for type in +shape-types+
          for position from 0
          do (setf (gethash type index) position))
    index))


;;;; ============================================
;;;; 2. BASE CLASS / ENCAPSULATION
;;;; ============================================

(defclass shape ()
  ((name
    :initarg :name
    :initform "Unnamed"
    :reader shape-name)

   (color
    :initarg :color
    :initform :white
    :reader shape-color)))


;;;; ============================================
;;;; 3. INHERITANCE
;;;; ============================================

(defclass circle (shape)
  ((radius
    :initarg :radius
    :reader circle-radius)))

(defclass rectangle (shape)
  ((width
    :initarg :width
    :reader rectangle-width)

   (height
    :initarg :height
    :reader rectangle-height)))


;;;; ============================================
;;;; 4. POLYMORPHISM
;;;; ============================================

(defgeneric shape-area (object)
  (:documentation "Calculate the area of a shape."))

(defgeneric describe-shape (object)
  (:documentation "Describe an object using polymorphism."))


;; Circle implementation
(defmethod shape-area ((object circle))
  (* pi
     (expt (circle-radius object) 2)))

(defmethod describe-shape ((object circle))
  (format t
          "Circle: ~A | Color: ~A | Area: ~,2F~%"
          (shape-name object)
          (shape-color object)
          (shape-area object)))


;; Rectangle implementation
(defmethod shape-area ((object rectangle))
  (* (rectangle-width object)
     (rectangle-height object)))

(defmethod describe-shape ((object rectangle))
  (format t
          "Rectangle: ~A | Color: ~A | Area: ~,2F~%"
          (shape-name object)
          (shape-color object)
          (shape-area object)))


;;;; ============================================
;;;; 5. HEXADECIMAL AND BINARY OUTPUT
;;;; ============================================

(defun print-8x8-number-grid (radix)
  (dotimes (row 8)
    (dotimes (column 8)
      (let ((value (+ (* row 8) column)))
        (ecase radix
          (:hex (format t "~8,'0X " value))
          (:binary (format t "~16,'0B " value)))))
    (terpri)))

(defun print-8x8-number-tables ()
  (format t "~%WMX Lisp Hexadecimal (00-3F):~%")
  (print-8x8-number-grid :hex)
  (format t "~%WMX Lisp Binary (000000-111111):~%")
  (print-8x8-number-grid :binary))


;;;; ============================================
;;;; 6. COMPLEXITY ANALYSIS
;;;; ============================================

(defun complexity-analysis ()
  (format t "~%WMX Complexity Analysis~%")
  (format t "-----------------------~%")
  (format t "Circle area:       O(1)~%")
  (format t "Rectangle area:    O(1)~%")
  (format t "Enum list lookup:  O(n)~%")
  (format t "Enum hash lookup:  O(1) expected~%")
  (format t "Object storage:    O(1) per fixed-size object~%"))

;;;; ============================================
;;;; 6. EXECUTION
;;;; ============================================

(defun run-wmx-oop ()
  (let ((objects
          (list
           (make-instance 'circle
                          :name "WMX Circle"
                          :color :green
                          :radius 5)

           (make-instance 'rectangle
                          :name "WMX Rectangle"
                          :color :blue
                          :width 10
                          :height 4))))

    (format t "~%===The Web Machine X v0.3===~%")

    (dolist (object objects)
      (describe-shape object))

    (print-8x8-number-tables)
    (complexity-analysis)

    (format t "~%Enumeration validation: ~A~%"
            (valid-shape-type-p :circle))))

;; Start the module
(run-wmx-oop)
