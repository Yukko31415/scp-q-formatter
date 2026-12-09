

(uiop:define-package #:scp-q-formatter/error
  (:use #:cl-scheme-like-syntax)
  (:mix #:cl-scheme-like-syntax #:uiop #:alexandria)
  (:export #:invalid-answer-number
	   #:invalid-question-sentence
	   #:question-parse-time-error
	   #:too-few-options
	   #:unmatch-question-number))


(uiop:define-package #:scp-q-formatter
  (:use #:cl-scheme-like-syntax)
  (:mix #:cl-scheme-like-syntax #:uiop #:alexandria #:scp-q-formatter/error)
  (:export #:main))
