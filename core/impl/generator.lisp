
(cl:in-package #:scp-q-formatter//generator.impl)



#| ---------------------------------------- |#
;; 内容の変わらない文字列、                 ;;
;; 問題文を生成する関数を定義するパッケージ ;; 
#| ---------------------------------------- |#



;;;; --------------
;; header, footer


(defparameter *header*
  (format nil "~{~A~^~%~}"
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


(defparameter *js-start* "<script type=\"text/javascript\">")

(defparameter *js-end* "</script>")



;;;; ---------------
;; js-comment & fn


(defparameter *answer-data-commnet*
  "
/* =========================================================
   解答データ（ここを書き換えて使う）
   answerN は「問N」の選択肢ごとの文字列を、
   ラジオボタンの value（1始まり）の順に並べた配列。
   問題を増やすときは answer3, answer4 … を足すだけ。
   ========================================================= */
")


(defparameter *TrueOrFalse*
  "
/* =========================================================
   TrueOrFalse(number)
   ・number … 問題番号（1始まり）
   ・quizN フォームで選ばれたラジオの value を読み、
     answerN 配列の「value - 1」番目の文字列を
     ansN の innerHTML に書き込む
   ========================================================= */

function TrueOrFalse(number) {
  // 1. 対象のフォームと出力先を取得
  var form = document.getElementById(\"quiz\" + number);
  var out  = document.getElementById(\"ans\" + number);
  if (!form || !out) {
    console.warn(\"quiz\" + number + \" または ans\" + number + \" が見つかりません\");
    return;
  }

  // 2. 解答リストを取得
  var list = window[\"answer\" + number];
  if (!list || !list.length) {
    console.warn(\"answer\" + number + \" が定義されていません\");
    out.innerHTML = \"〔解答データが未定義です〕\";
    return;
  }

  // 3. 選択中のラジオボタンを取得（未選択なら案内を出す）
  var checked = form.querySelector('input[name=\"answer\"]:checked');
  if (!checked) {
    out.innerHTML = \"選択肢を選んでから解答してください。\";
    return;
  }

  // 4. value（1始まり）→ 配列のインデックス（0始まり）に変換
  var index = Number(checked.value) - 1;
  var text  = list[index];

  if (text === undefined) {
    out.innerHTML = \"〔選択肢 \" + checked.value + \" に対応する解答がありません〕\";
    return;
  }

  // 5. 書き込み
  out.innerHTML = text;
}
")



(defmacro with-header-and-footer (stream &body body)
  "with-header-and-footer ( stream: value stream; { form }+ )"
  `(progn (format ,stream "~A~2%" *header*)
          ,@body
          (format ,stream "~2%~A" *footer*)))

(defmacro with-js-block ((stream &key (true *answer-str/true*) (false *answer-str/false*)) &body body)
  "with-js-block ( ( stream { key+ } ) { form+ } )
   key ::= \":true\" true:  value string;
         | \":false\" false: value string;"
  `(let ((*answer-str/true* ,true)
         (*answer-str/false* ,false))
     (format ,stream "~%~A~2%~A~2%" *js-start* *answer-data-commnet*)
     ,@body
     (format ,stream "~2%~A~%~A" *trueorfalse* *js-end*)))



;;;; -------------
;; question-html


;; Q.  次のうち、「SCP-4666 - ユールマン」のオブジェクトクラスは何でしょう？
;; 
;; ① Euclid
;; ② Keter
;; ③ Archon
;; ④ Argus
;; 
;; 解答 ② 

;; <p><b>問1:</b> 次のうち、「SCP-4666 - ユールマン」のオブジェクトクラスは何でしょう？</p>
;;     <form id="quiz1" name="quiz1">
;;         <input name="answer" type="radio" value="a"> Euclid<br>
;;         <input name="answer" type="radio" value="b"> Keter<br>
;;         <input name="answer" type="radio" value="c"> Archon<br>
;;         <input name="answer" type="radio" value="d"> Argus<br>
;;         <br>
;;         <input onclick="TrueOrFalse1()" type="button" value="解答する">
;;     </form>
;; <p id="ans1">〔解答はここに表示されます〕</p>


(defparameter *question-html-header*
  (formatter "<p><b>問~A:</b> ~A</p>~%    <form id=\"quiz~0@*~A\" name=\"quiz~0@*~A\">"))

(defparameter *question-html-footer*
  (macrolet ((footer ()
               `(formatter
                 ,(string-append
                   "        <br>~%"
                   "        <input onclick=\"TrueOrFalse(~A)\" type=\"button\" value=\"解答する\">~%"
                   "    </form>~%"
                   "<p id=\"ans~0@*~A\">〔解答はここに表示されます〕</p>"))))
    (footer)))

(defparameter *question-html-option*
  (formatter "         <input name=\"answer\" type=\"radio\" value=\"~A\"> ~A<br>"))




(defun print-question-html (stream &key number statement options)
  ;; print-question-html ( stream { key+ } )
  ;;  key ::= \"number\"    num:  value integer;
  ;;        | \"statement\" str:  value string;
  ;;        | \"options\"   list: values list;
  (fresh-line)
  (funcall *question-html-header* stream number statement)
  (terpri stream)

  (class:do-options ((str) options count)
    (funcall *question-html-option* stream count str)
    (fresh-line stream))

  (funcall *question-html-footer* stream number)
  (fresh-line stream))

(defun make-question-html-printer (questions &aux (number 0))
  (lambda (stream)
    (let ((question (pop@ questions))
          (num      (inc@ number)))
      (if (null? question) nil
          (progn (class:with-question-slots (state opt ans) question
                   (declare (ignore ans))
                   (print-question-html stream :number num
                                               :statement state
                                               :options opt))
                 t)))))

(defmacro with-question-html-printer ((printer questions) &body body &aux (fn (string->symbol "fn")))
  "with-question-html-printer ( ( printer questions ) { form+ } )"
  `(let ((,fn (make-question-html-printer ,questions)))
     (flet ((,printer (stream) (funcall  ,fn stream)))
       ,@body)))


;;;; -----------
;; question-js


(defparameter *answer-data-header* (formatter "var answer~A = ["))

(defparameter *answer-data-footer* "];")

(defparameter *answer-str/true* "正解です！")

(defparameter *answer-str/false* "不正解です。")

(defun print-answer-option (stream true? sup)
  (princ "    " stream)
  (prin1 (format nil
                 "~A~@[ ~A~]"
                 (if true? *answer-str/true* *answer-str/false*)
                 sup)
         stream))

(defun print-answer-data (stream &key q-num a-num options)
  ;; print-answer-data (stream { key+ })
  ;;  key ::= \":q-num\"   question : value number
  ;;        | \":a-num\"   answer   : value number
  ;;        | \":options\" options  : value list  
  (fresh-line stream)
  (funcall *answer-data-header* stream q-num)
  (fresh-line stream)
  (class:do-options ((str sup) options count) (declare (ignore str))
    (when (< 1 count) (princ #\, stream))
    (fresh-line stream)
    (print-answer-option stream (= count a-num) sup))
  (fresh-line stream)
  (princ *answer-data-footer* stream)
  (values))


(defun make-answer-data-printer (questions &aux (number 0))
  (lambda (stream)
    (let ((question (pop@ questions))
          (num (inc@ number)))
      (if (null? question) nil
          (progn (class:with-question-slots (state opt ans) question
                   (declare (ignore state))
                   (print-answer-data stream :q-num num
                                             :a-num ans
                                             :options opt))
                 t)))))


(defmacro with-answer-data-printer ((printer questions) &body body &aux (fn (string->symbol "fn")))
  "with-answer-data-printer ( ( printer questions ) { form+ } )"
  `(let ((,fn (make-answer-data-printer ,questions)))
     (flet ((,printer (stream) (funcall  ,fn stream)))
       ,@body)))















