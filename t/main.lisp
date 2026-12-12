
(in-package #:scp-q-formatter+t//main)


(deftest header ()
  (is (string=? generator:*header*
                (format nil "~{~A~%~}~%"
                        '("[[include component:coltop show=▶ クイズ|hide=▲ 閉じる]]"
                          "[[html]]"
                          "<!DOCTYPE html>"
                          "<html>"
                          "<head>"
                          "  <meta content=\"width=device-width,initial-scale=1.0\" name=\"viewport\">"
                          "  <style>"
                          "    @import url(\"https://d3g0gp89917ko0.cloudfront.net/v--291054f06006/common--theme/base/css/style.css\");"
                          "    @import url(\"https://scp-jp.wdfiles.com/local--code/component%3Atheme/2\");"
                          "  </style>"
                          "  <title>問答部門からの挑戦状</title>"
                          "</head>"
                          "<body>")))))

(deftest footer ()
  (is (string=? generator:*footer*
                (format nil "~{~A~^~%~}"
                        '("</body>"
                          "</html>"
                          "[[/html]]"
                          "[[include component:colend hide=▲ クイズを閉じる]]")))))

(deftest js-start ()
  (is (string=? generator:*js-start*
                (format nil "<script type=\"text/javascript\">~%~%"))))

(deftest js-end ()
  (is (string=? generator:*js-end*
                (format nil "</script>~%~%"))))


(deftest constant-check ()
  (header)
  (footer)
  (js-start)
  (js-end))




(deftest test-all ()
  ;; Bind *PACKAGE* so that names of tests printed have package names,
  ;; and M-. works on them in Slime.
  (let ((*package* (find-package :common-lisp))
        (*print-case* :upcase)
        (*print-indentation* 2)
        (*print-duration* nil)
        (*print-compactly* nil)
        (*print-parent* t)
        (*print-backtrace* t)
        (*defer-describe* nil)
        (*rerun-context* nil))
    (constant-check)))


(defun test (&key (debug nil) (print 'unexpected) (describe 'unexpected))
  (let ((try::*allow-nested-try* t)
        ;; Bind *PACKAGE* so that names of tests printed have package
        ;; names, and M-. works on them in Slime.
        (*package* (find-package :common-lisp))
        (*print-compactly* t)
        (*print-parent* nil)
        (*defer-describe* t))
    (warn-on-tests-not-run ((find-package :scp-q-formatter+t))
      (print (try 'test-all :debug debug :print print :describe describe)))))













