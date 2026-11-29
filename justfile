
[arg("client", long="client")]
[arg("port", long="port")]
exec port="4005" client="sly":
    sbcl --noinform --eval '(asdf:load-system :scp-q-formatter)' \
         --eval '(asdf:load-system :{{ if client == "slime" { "swank" } else { "slynk" } }})' \
    	 --eval '({{ if client == "slime" { "swank" } else { "slynk" } }}:create-server :port {{ port }} :dont-close t)'

app := justfile_directory()
make:
    ocicl install
    cl -S '{{ app }}' \
       -o '{{ app }}/scp-q-formatter' \
        '(asdf:initialize-source-registry \
    	   (list :source-registry (list :directory (uiop:getcwd)) :inherit-configuration)) \
    	 (asdf:make :scp-q-formatter)'

test:
    ocicl install
    cl -S '{{ app }}' \
        '(asdf:initialize-source-registry \
    	   (list :source-registry (list :directory (uiop:getcwd)) :inherit-configuration)) \
    	 (asdf:test-system :scp-q-formatter)'
