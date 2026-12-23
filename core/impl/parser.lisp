
(cl:in-package scp-q-formatter//parser.impl)


;; パーサーの構造を手書きループ（v0.8.2）から `cl-yacc' を使ったものに変更
;; 実装に対するベンチマーク比較は以下

#| --------------------------------------------------------------------------------------------------- |#
;; 指標	                旧（alexa＋手書きループ）     新（alexa＋多層 cl-yacc）	  差                   ;;
;; --------------------------------------------------------------------------------------------------- ;;
;; 実時間（中央値）     1.062 s	                      1.229 s	                  +15.7%               ;;
;; 実時間（平均）       1.067 s	                      1.229 s	                  +15.2%               ;;
;; 1 パースあたり       106.2 µs	              122.9 µs	                  +16.7 µs            ;;
;; 1 文字あたり時間     87.2 ns	                      100.9 ns	                  +13.7 ns             ;;
;; スループット	        11.47 M 文字/秒	              9.91 M 文字/秒	          -13.6%               ;;
;; consed	        1.0430 GB	              1.4248 GB	                  +36.6%（+382 MB）    ;;
;; 1 パースの consed	104.3 KB	              142.5 KB	                  +38.2 KB             ;;
;; 1 文字あたり consed	85.6 B	                      117.0 B	                  +31.4 B              ;;
;; GC 時間	        0.077 s（7.3%）	              0.106 s（8.6%）	          +38%                 ;;
;; 非 GC 時間           0.979 s	                      1.123 s	                  +14.7%               ;;
;; user	                0.943 s	                      1.109 s	                  +17.6%               ;;
;; system	        0.121 s	                      0.128 s	                  +5.8%                ;;
;; 変動係数	        1.35%	                      0.19%	                  ----                 ;;
#| --------------------------------------------------------------------------------------------------- |#

#| ----------------------------------------------------------------------------- |#
;; 成分	                          増分	      全体増分（+0.173 s）に対する割合   ;;
;; ----------------------------------------------------------------------------- ;;
;; 計算そのもの（user）	          +166 ms     約 96%                             ;;
;; うち GC（run 時間の GC 分）	  +32 ms      約 18%                             ;;
;; system（ページフォールト等）	  +7 ms	      約 4%                              ;;
#| ----------------------------------------------------------------------------- |#

;; 特にコンスにおいて前実装に遅れをとっており、GC 時間の延長による速度遅延が +15.8% ほど。
;; しかし、 `cl-yacc' を用いた際のコードの健全性をより高く保てるので、以降はこれらを採用する。



(defun circled-num? (char)
  (let ((circled-1  (load-time-value (char->code #\①)))
	(circled-20 (load-time-value (char->code #\⑳)))
	(char-code (char->code char)))
    (<= circled-1 char-code circled-20)))

(defun circled->integer (char)
  ;; 丸数字を普通の数字に変換する
  (let ((char-code (char->code char)))
    (- char-code (load-time-value (1- (char->code #\①))))))


(eval-when (:compile-toplevel :load-toplevel :execute)
  (defmacro make-lexer (token-list &optional (passthroughs nil passthroughs?))
    (alexandria:with-gensyms (cons tok val)
      `(lambda ()
         (let* ((,cons (pop@ ,token-list))
                (,tok (car ,cons))
                (,val (cdr ,cons)))
           ,(if passthroughs?
                `(if (member ,tok ,passthroughs :test #'eq)
                     (values :passthrough ,cons)
                     (values ,tok ,val))
                `(values ,tok ,val))))))

  (defmacro parse (parser tokens &key (passthroughs nil passthroughs?))
    `(yc:parse-with-lexer
      ,(if passthroughs?
           `(make-lexer ,tokens ,passthroughs)
           `(make-lexer ,tokens))
      ,parser))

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
    (cons :string term)))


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
  (:terminals (:passthrough :bs :pipe))

  (applied
   (tail          #'list)
   (token applied #'cons))

  (tail
   (token :bs #'ignore-right)
   token)
  
  (token
   (escaped  (re-tokenize :string))
   (:pipe    (re-tokenize :pipe))
   ps)

  (escaped (:bs term #'ignore-left))
  (ps      (:bs :passthrough #'ignore-left)
           :passthrough)

  (term :pipe :bs))


;; build-option-string

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun %build-option-string (string1 &optional pipe string2)
    (declare (ignore pipe))
    (flet ((str (list) (apply #'string-append list)))
      (cond
        ((and string1 string2) (list (str string1) (str string2)))
        (string1               (list (str string1) nil))))))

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
         (escaped   (parse apply-escape tokenized
                           :passthroughs '(:string)))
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
  (:terminals (:Q. :passthrough))

  (questions
   (question questions #'cons)
   (question #'list))

  (question
   (:Q. others #'ignore-left))

  (others
   (other others #'cons)
   (other #'list))

  (other :passthrough))

(defun make-questions (questions)
  (loop :for q :in questions
        :collect (let ((statement   (cdr (pop@ q)))
                       (opt-and-ans (make-opt-and-ans q)))
                   (class:make-question statement
                                        (car opt-and-ans)
                                        (cdr opt-and-ans)))))


(defun parse-qstring (string)
  (let* ((tokenized (tokenize #'q-lexer string))
         (questions (parse split-questions tokenized
                           :passthroughs '(:opnum :answer :string))))
    (make-questions questions)))


























































