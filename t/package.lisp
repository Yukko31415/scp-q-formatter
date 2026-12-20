

(uiop:define-package #:scp-q-foematter+t//package
    (:use #:cl))
(in-package #:scp-q-foematter+t//package)


(uiop:define-package scp-q-formatter+t//main
    (:nicknames scp-q-formatter+t)
  (:use try cl-sls)
  (:local-nicknames (generator scp-q-formatter//generator.impl))
  (:export test))




