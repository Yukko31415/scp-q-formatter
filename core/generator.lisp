
(in-package #:scp-q-formatter//generator)



#| ---------------------------------------- |#
;; 内容の変わらない文字列、                 ;;
;; 問題文を生成する関数を定義するパッケージ ;; 
#| ---------------------------------------- |#



(defparameter *header*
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
	    "<body>")))


(defparameter *footer*
  (format nil "~{~A~^~%~}"
	  '("</body>"
	    "</html>"
	    "[[/html]]"
	    "[[include component:colend hide=▲ クイズを閉じる]]")))


(defparameter *js-start* (format nil "<script type=\"text/javascript\">~%~%"))

(defparameter *js-end* (format nil "</script>~%~%"))

