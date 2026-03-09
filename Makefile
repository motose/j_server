all:
	gcc -O2 -shared -fPIC wrapper.c \
	-o libwrapper.so \
	-lmicrohttpd \
	-lmysqlclient
