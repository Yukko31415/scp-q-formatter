
(in-package scp-q-formatter//class.impl)


#| ------------------------------------------ |#
;; 問題を構成する基本的なクラス構造を定義する ;;
#| ------------------------------------------ |#


(defclass option ()
  ((str :initarg :str :reader option-str)
   (sup :initarg :sup :reader option-sup)))

(defclass question ()
  ((state   :initarg :state   :reader question-state)
   (options :initarg :options :reader question-options)
   (ans     :initarg :ans     :reader question-ans)))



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


   options ::= ( { option+ } )
   option  ::= ( str sup )

   str : value string;
   sup : value (or string null);"
  (loop :for l :in list
        :collect (destructuring-bind (str sup) l
                   (make-option str sup))))


 


















