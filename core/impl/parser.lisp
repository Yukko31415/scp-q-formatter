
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


(defun tokenize (lexer string &aux (l (funcall lexer string)))
  (loop :for tok := (funcall l)
        :while tok
        :collect tok))

(defun re-tokenize (tok)
  (lambda (term) (cons tok term)))


(defun ignore-left (a b)
  (declare (ignore a))
  b)

(defun ignore-right (a b)
  (declare (ignore b))
  a)

(defun escape (pipe term)
  (declare (ignore pipe))
  (cons :string term))

(defun make-lexer (token-list)
  (lambda (&aux (list (pop@ token-list)))
    (values (car list) (cdr list))))

(defun parse (parser tokens)
  (yc:parse-with-lexer (make-lexer tokens) parser))


;;;; --------------
;; q-option-lexer


(lexer:define-string-lexer q-option-lexer
  ((:bs "\\"))
  ("[^{{BS}}{{BS}}{{BS}}|]+" (return (cons :string $@)))
  ("{{BS}}{{BS}}"            (return (cons :bs $@)))
  ("{{BS}}|"                 (return (cons :pipe $@))))


;; apply-escape

(yc:define-parser apply-escape
  (:start-symbol applied)
  (:terminals (:string :bs :pipe))

  (applied
   (tail          #'list)
   (token applied #'cons))

  (tail
   (token :bs #'ignore-right)
   token)
  
  (token
   (escaped  (re-tokenize :string))
   (:string  (re-tokenize :string))
   (:pipe    (re-tokenize :pipe)))

  (escaped (:bs term #'ignore-left))

  (term :pipe :string :bs))

;; build-option-string

(defun %build-option-string (string1 &optional pipe string2)
  (declare (ignore pipe))
  (flet ((str (list) (apply #'string-append list)))
    (cond
      ((and string1 string2) (list (str string1) (str string2)))
      (string1               (list (str string1) nil)))))

(yc:define-parser build-option-string
  (:start-symbol strings)
  (:terminals (:string :pipe))

  (strings
   (string1 :pipe string2 #'%build-option-string)
   (string1               #'%build-option-string))

  (string1 (:string #'list)
           (:string string1 #'cons))
  (string2 (term #'list)
           (term string2 #'cons))

  (term :string :pipe))


;; make-option-string

(defun make-option-string (string)
  (let* ((tokenized (tokenize #'q-option-lexer string))
         (escaped   (parse apply-escape tokenized))
         (built     (parse build-option-string escaped)))
    built))


;; extract-options-and-answer

(yc:define-parser extract-options-and-answer
  (:start-symbol opt-and-ans)
  (:terminals (:opnum :string :answer))

  (opt-and-ans
   (options :answer #'cons))

  (options
   (option options #'cons)
   (option #'list))

  (option
   (:opnum :string #'cons)))


;; make-options

(defun make-options (tokens)
  (loop :for (number . string) :in tokens
        :for check-num :from 1

        :do (assert (= check-num number) (number)
                    "問題番号 ~A が正しくありません。（正しくは ~A ）"
                    number check-num)
        :collect (make-option-string string)))

;; make-opt-and-ans

(defun make-opt-and-ans (tokens)
  (let* ((opt-and-ans (parse extract-options-and-answer tokens))
         ;; (options . answer-number)
         (ans (cdr opt-and-ans))
         (opt (car opt-and-ans)))
    (cons (class:make-options (make-options opt)) ans)))


;;;; -------
;; q-lexer

(lexer:define-string-lexer q-lexer
  ((:not-newline "[^\\r\\n]+")
   (:spaces      "[\\t\\f\\v ]*")
   (:circled     "[①-⑳]")
   (:bs          "\\"))
  ((eager "Q{{BS}}.{{SPACES}}")                    (return (cons :Q.     $@)))
  ((eager "({{CIRCLED}}){{SPACES}}")               (return (cons :opnum  (circled->integer (char $@ 0)))))
  ((eager "解答{{SPACES}}({{CIRCLED}}){{SPACES}}") (return (cons :answer (circled->integer (char $1 0)))))
  ("{{NOT-NEWLINE}}"                               (return (cons :string $@)))
  ("[{{BS}}r?{{BS}}n]+" nil))

(yc:define-parser split-questions
  (:start-symbol questions)
  (:terminals (:Q. :opnum :answer :string))

  (questions
   (question questions #'cons)
   (question #'list))

  (question
   (:Q. others #'ignore-left))

  (others
   (other others #'cons)
   (other #'list))

  (other
   (:opnum  (re-tokenize :opnum))
   (:answer (re-tokenize :answer))
   (:string (re-tokenize :string))))


(defun make-questions (questions)
  (loop :for q :in questions
        :collect (let ((statement   (cdr (pop@ q)))
                       (opt-and-ans (make-opt-and-ans q)))
                   (class:make-question statement
                                        (car opt-and-ans)
                                        (cdr opt-and-ans)))))


(defun parse-qstring (string)
  (let* ((tokenized (tokenize #'q-lexer string))
         (questions (parse split-questions tokenized)))
    (make-questions questions)))


























































