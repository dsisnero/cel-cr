.PHONY: install update format lint test clean fmt-docs

install:
	shards install

update:
	shards update

format:
	crystal tool format src spec

lint:
	ameba src spec

fmt-docs:
	rumdl fmt docs/

test:
	crystal spec

clean:
	rm -rf bin/ lib/ .shards/ .crystal-cache/
