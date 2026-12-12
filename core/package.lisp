

(uiop:define-package #:scp-q-formatter//package
    (:use #:cl))
(in-package #:scp-q-formatter//package)


(uiop:define-package scp-q-formatter//error
    (:use cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:export #:invalid-answer-number
	   #:invalid-question-sentence
	   #:question-parse-time-error
	   #:too-few-options
	   #:unmatch-question-number))

(uiop:define-package scp-q-formatter//generator
    (:use cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria)
  (:export #:*header*
	   #:*footer*
	   #:*js-start*
	   #:*js-end*))


(uiop:define-package scp-q-formatter//main
    (:nicknames scp-q-formatter)
  (:use #:cl-sls)
  (:mix #:cl-sls #:uiop #:alexandria
	scp-q-formatter//error
	scp-q-formatter//generator)
  (:export #:main))
