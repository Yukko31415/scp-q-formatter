
(uiop:define-package #:scp-q-formatter/tests
  (:use #:parachute #:cl-sls)
  (:local-nicknames (#:main #:scp-q-formatter)))

(in-package #:scp-q-formatter/tests)


(define-test header
    (is string=? main::*header*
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
		  "<body>"))))

(define-test footer
    (is string=? main::*footer*
	(format nil "~{~A~^~%~}"
		'("</body>"
		  "</html>"
		  "[[/html]]"
		  "[[include component:colend hide=▲ クイズを閉じる]]"))))

(define-test js-start
  (is string=? main::*js-start*
      (format nil "<script type=\"text/javascript\">~%~%")))

(define-test js-end
    (is string=? main::*js-end*
	(format nil "</script>~%~%")))












