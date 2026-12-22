

(uiop:define-package #:scp-q-formatter//package
    (:use #:cl))
(in-package #:scp-q-formatter//package)


;;;; ----
;; impl

(uiop:define-package scp-q-formatter//error.impl
    (:use cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:export #:invalid-answer-number
	   #:invalid-question-sentence
	   #:question-parse-time-error
	   #:too-few-options
	   #:unmatch-question-number))



(uiop:define-package scp-q-formatter//class.impl
    (:use cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:export #:do-options  #:make-options #:make-question
           #:with-question-slots))

(uiop:define-package scp-q-formatter//parser.impl
    (:use cl-sls)
  (:local-nicknames (class scp-q-formatter//class.impl)
                    (lexer alexa)
                    (yc yacc))
  (:export #:parse-qstring))

(uiop:define-package scp-q-formatter//generator.impl
    (:use cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:local-nicknames (class scp-q-formatter//class.impl))
  (:export #:with-answer-data-printer #:with-header-and-footer #:with-js-block
           #:with-question-html-printer))

;;;; ----
;; main

(uiop:define-package scp-q-formatter//main
    (:nicknames scp-q-formatter)
  (:use #:cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:local-nicknames (class     scp-q-formatter//class.impl)
                    (parser    scp-q-formatter//parser.impl)
                    (generator scp-q-formatter//generator.impl))
  (:export #:main))
