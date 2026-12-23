

(asdf:defsystem :scp-q-formatter
  :description "SCP財団問答部門のモック作成を簡単にするスクリプト"
  :version     (:read-file-form "VERSION.txt")
  :author      "Yukko31415"
  :license     "CC0"
  :in-order-to     ((test-op (test-op :scp-q-formatter+t)))
  :build-operation "program-op"
  :entry-point     "scp-q-formatter:main"
  :depends-on      (:alexandria :cl-scheme-like-syntax :alexa :yacc)
  :serial t
  :components
  ((:module "core"
    :components ((:file "package")
                 (:module "impl"
                  :components ((:file "error")
                               (:file "class")
                               (:file "parser")
                               (:file "generator")))
		 (:file "main")))))

(cl:defpackage #:scp-q-formatter//package (:use))

#+sb-core-compression
(defmethod asdf:perform ((o asdf:image-op) (c asdf:system))
  (uiop:dump-image (asdf:output-file o c) :executable t :compression t))


















