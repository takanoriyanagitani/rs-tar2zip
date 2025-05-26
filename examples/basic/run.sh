#!/bin/sh

itar="./sample.d/input.tar"

geninput(){
	echo generating input tar file...

	mkdir -p sample.d

	echo hw1 > ./sample.d/hw1.txt
	echo hw2 > ./sample.d/hw2.txt

	find sample.d -type f -name '*.txt' |
		xargs \
			tar \
			  --create \
			  --verbose \
			  --file /dev/stdout |
			dd \
				if=/dev/stdin \
				of="${itar}" \
				bs=1048576 \
				status=none
}

test -f "${itar}" || geninput

mkdir -p ./sample.d/out.d

echo converting a tar to a zip...
cat "${itar}" |
	wazero \
		run \
		-env ENV_OUT_ZIPNAME=/guest-o.d/out.zip \
		-mount "${PWD}/sample.d/out.d:/guest-o.d" \
		./basic.wasm

echo
echo listing the zip...
unzip -lv ./sample.d/out.d/out.zip
