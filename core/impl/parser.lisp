
(in-package scp-q-formatter//parser.impl)



(defun circled-num? (char)
  (let ((circled-1  (load-time-value (char->code #\①)))
	(circled-20 (load-time-value (char->code #\⑳)))
	(char-code (char->code char)))
    (<= circled-1 char-code circled-20)))

(defun circled->integer (char)
  ;; 丸数字を普通の数字に変換する
  (let ((char-code (char->code char)))
    (- char-code (load-time-value (1- (char->code #\①))))))

(defmacro collect-tokens (lexer string)
  `(loop :with lexer := (,lexer ,string)
         :for tok := (funcall lexer)
         :while tok
         :collect tok))


;;;; --------------
;; q-option-lexer

(lexer:define-string-lexer q-option-lexer
  ((:bs "\\"))
  ("[^{{BS}}{{BS}}{{BS}}|]+" (return (cons :string $@)))
  ("{{BS}}{{BS}}"            (return (cons :bs $@)))
  ("{{BS}}|"                 (return (cons :pipe $@))))

(defun apply-escape (tokens &aux escape?)
  (loop :for (type . val) :in tokens
        :if escape?
          :collect (cons :string val)
          :and :do (set@ escape? nil) :else
        :if (eq type :bs)
          :do (set@ escape? t)
        :else
          :collect (cons type val)))

(defmacro extract-option@ (tokens &optional (split-by-pipe? T))
  `(loop :while ,tokens
         :for (type . val) := (pop@ ,tokens)
         :until ,(if split-by-pipe? '(eq type :pipe) nil)
         :collect val))

(defun %make-option (tokens)
  (let ((str (extract-option@ tokens t))
        (sup (extract-option@ tokens nil)))
    (values str sup)))

(defun make-option (list1 list2)
  (values
   (when list1
     (with-output-to-string (stream)
       (dolist (string list1) (princ string stream))
       stream))
   (when list2
     (with-output-to-string (stream)
       (dolist (string list2) (princ string stream))
       stream))))

(defun parse-option (string)
  (let* ((tokens  (collect-tokens q-option-lexer string))
         (escaped (apply-escape tokens)))
    (values->list (call-with-values #'make-option (%make-option escaped)))))

(defun check-options (tokens)
  (loop :for (op str) :on tokens :by #'cddr
        :for num :from 1
        :if (eq (car op) :opnum)
          :do (assert (= (cdr op) num))
          :and :collect (parse-option (cdr str)) :into options :else
        :if (eq (car op) :answer)
          :do (return (values (class:make-options options) (cdr op)))))

;;;; -------
;; q-lexer

(lexer:define-string-lexer q-lexer
  ((:not-newline "[^\\r\\n]+")
   (:spaces      "[\\t\\f\\v ]*")
   (:circled     "[①-⑳]"))
  ((eager "Q\\.{{SPACES}}")                        (return (cons :Q.     $@)))
  ((eager "({{CIRCLED}}){{SPACES}}")               (return (cons :opnum  (circled->integer (char $@ 0)))))
  ((eager "解答{{SPACES}}({{CIRCLED}}){{SPACES}}") (return (cons :answer (circled->integer (char $1 0)))))
  ("{{NOT-NEWLINE}}"                               (return (cons :string $@)))
  ("[\\r?\\n]+" nil))

(defun collect-questions (tokens)
  (loop :while tokens
        :collect (cons (pop@ tokens)
                       (loop :for (key . val) := (car tokens)
                             :until (eq key :Q.)
                             :while tokens
                             :collect (pop@ tokens)))))

(defun make-question (list)
  (destructuring-bind (Q. string &rest options) list
    (declare (ignore Q.))
    (let-values   (((options ans) (check-options options)))
      (class:make-question (cdr string) options ans))))

(defun parse-qstring (string)
  "parse-qstring ( string ) => list

   list ::= ( { question+ } )
   question : value string;"
  (loop :for list :in (collect-questions (collect-tokens q-lexer string))
        :collect (make-question list)))

















































