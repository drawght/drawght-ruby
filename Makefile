# Environment
SHELL = /bin/bash

.SUFFIXES: .rb .gemspec .zip
.PHONY: test
.SILENT:

# Commands
grep = $(shell command -v grep)
cut = $(shell command -v cut)
git = $(shell command -v git)
bundle = $(shell command -v bundle)
bundle.exec = $(bundle) exec
ruby = $(shell command -v ruby)
ruby.run = $(bundle.exec) $(ruby) run.rb
gem = $(shell command -v gem)

# Variables
file =

help:
#?$ make help
#?    Show this message to help use.
	$(grep) -e '^#?' Makefile | $(cut) -c3-

test:
#?$ make test [file=<FILE>]
#?    Run all tests or a single file FILE.
	$(ruby.run) ${@} ${file}

versioning:
#?$ make versioning [file=<FILE>]
#?    Creates versions files (module and tag file). Default module file is
#?    lib/drawght/version.rb.
#?    The version information is in the CHANGELOG.yaml file.
	$(ruby.run) ${@} ${file}

tagging: versioning
#?$ make tagging
#?    Create version tag.
#?    The version information is in the CHANGELOG.yaml file.
	read version file < <($(ruby.run) ${@}) && \
		$(git) tag -a $${version} -F $${file} && \
		$(git) tag -v $${version} 2> /dev/null

package: versioning
#?$ make package
#?    Creates Gem package.
	$(gem) build

release: package
#?$ make release
#?    Packages and pushes the Gem file to the RubyGems server.
	$(gem) push
