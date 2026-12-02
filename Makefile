APPJAIL?=appjail
JAILSDIR?=${.CURDIR}/jails
JAIL?=
NAME?=${JAIL}
ARGS?=

LIFECYCLE=start stop restart status shell
TARGETS=deploy ${LIFECYCLE} list

.MAIN: help
.PHONY: help deploy start stop restart status shell list
.NOTPARALLEL:

.if make(deploy)
.  if empty(JAIL)
.    error usage: make deploy JAIL=<jail> [NAME=<name>] [ARGS="<makejail args>"]
.  elif !exists(${JAILSDIR}/${JAIL}/Makejail)
.    error ${JAILSDIR}/${JAIL}/Makejail not found
.  endif
.endif

.for target in ${LIFECYCLE}
.  if make(${target}) && empty(NAME)
.    error usage: make ${target} JAIL=<jail> (or NAME=<name>)
.  endif
.endfor

help:
	@echo
	@echo 'usage: make <target> JAIL=<jail> [NAME=<name>] [ARGS="<makejail args>"]'
	@echo
	@echo 'targets:'
	@for target in ${TARGETS}; do \
		echo " - $$target"; \
	done
	@echo
	@echo 'jails:'
	@for mj in ${JAILSDIR:Q}/*/Makejail; do \
		[ -e "$$mj" ] || continue; \
		d=$${mj%/Makejail}; echo " - $${d##*/}"; \
	done
	@echo

deploy:
	cd ${JAILSDIR:Q}/${JAIL:Q} && ${APPJAIL} makejail -j ${NAME:Q} ${ARGS}

start stop restart status:
	${APPJAIL} ${.TARGET:Q} ${NAME:Q}

shell:
	${APPJAIL} login ${NAME:Q}

list:
	${APPJAIL} jail list
