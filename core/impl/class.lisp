
(cl:in-package scp-q-formatter//class.impl)


#| ------------------------------------------ |#
;; 問題を構成する基本的なクラス構造を定義する ;;
#| ------------------------------------------ |#


(defclass option ()
  ((str :initarg :str :reader option-str)
   (sup :initarg :sup :reader option-sup)))

(defclass question ()
  ((state   :initarg :state   :reader question-statement)
   (options :initarg :options :reader question-options)
   (ans     :initarg :ans     :reader question-ans)))


(defmacro with-question-slots ((statement options ans) question &body body)
  "with-question-slots ( ( statement options ans ) question { form+ } )
   statement   : name;
   options : name;
   ans     : name;"
  `(let ((,statement (question-statement ,question))
         (,options   (question-options ,question))
         (,ans       (question-ans ,question)))
     ,@body))


(defmacro do-options (((str &optional (sup nil sup?)) options &optional (count nil count?)) &body body &aux (var (string->symbol "var")))
  "do-options ( binding { form+ } )

   binding ::= ( slot options [ count: name; ] )
   slot    ::= ( str: name; [ sup: name; ] )

   options : value list"
  (let ((bindings `((,str (option-str ,var)))))
    (when sup?   (push@ `(,sup (option-sup ,var)) bindings))
    
    (let ((do-form `(progn (dolist (,var ,options)
                             ,(if count?
                                  `(let ,bindings ,@body (inc@ ,count))
                                  `(let ,bindings ,@body)))
                           (values))))

      (if count? `(let ((,count 1)) ,do-form) do-form))))


(defun make-question (state options ans)
  "make-question ( state options ans )  

   state   : value string;  
   options : value list;  
   ans     : value number;"
  (make-instance 'question
                 :state   state
                 :options options
                 :ans     ans))

(defun make-option (str sup)
  (assert (string? str))
  (assert (or (string? sup) (null? sup)))
  (make-instance 'option :str str :sup sup))

(defun make-options (list)
  "make-option ( ( { option+ } ) ) => list
   option ::= ( str: string; sup: string; )"
  (loop :for (str sup) :in list
        :collect (make-option str sup)))

;;;; ---------------------
;; print-opject question


(defun integer->circled (integer)
  (let ((code   (1- (char->code #\①))))
    (code->char (+ code integer))))

(defun print-options (options stream)
  (loop :for option :in options
        :for code :from 1
        :for char := (integer->circled code)
          :initially  (fresh-line stream)
        :do (format stream "~A ~A~@[|~A~]" char
                    (option-str option)
                    (option-sup option))
            (fresh-line stream)))

(defmethod print-object ((obj question) stream)
  (progn (fresh-line stream) (princ "------" stream) (fresh-line stream))
  (format stream "Q. ~A~2%" (question-statement obj))
  (print-options (question-options obj) stream)
  (terpri stream)
  (format stream "解答 ~A" (integer->circled (question-ans obj)))
  (progn (fresh-line stream) (princ "------" stream) (fresh-line stream)))






















