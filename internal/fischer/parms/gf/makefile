#!make

# makefile for joeis-lite/parms/gf - (exponential) generating functions
# @(#) $Id$
# 2026-11-03, Georg Fischer
#
GITS=../../../../..
COMMON=$(GITS)/OEIS-mat/common
LITE=$(GITS)/joeis-lite
FISCHER=$(LITE)/internal/fischer
REFLECT=$(FISCHER)/reflect
JOEIS=$(GITS)/joeis
HERE=$(GITS)/joeis-lite/internal/fischer/parms/gf
DBAT=java -jar $(GITS)/dbat/dist/dbat-lite.jar -e UTF-8 -c worddb
HOLREC=$(GITS)/OEIS-mat/holrec
ROBOT=$(GITS)/OEIS-mat/robot
SRC=src/irvine/oeis
MANY=29061947
# JOPT=-Ddebug=$(D) -Xmx2g -Xss1g -Duser.language=en -Dprog.root=./prog -Doeis.verbose=$(VERBOSE) -Doeis.priority="java,gp" -Doeis.timeout=$(TO)
JOPT=-Ddebug=$(D) -Xmx2800m -Xss800m -Duser.language=en -Dprog.root=./prog -Doeis.verbose=$(VERBOSE) -Doeis.priority="java,gp" -Doeis.timeout=$(TO)
ifeq ($(OS),Windows_NT)
    CPS=;
else
    CPS=:
endif
JAVA=java $(JOPT) -cp "$(LITE)/dist/joeis-lite.jar$(CPS)$(JOEIS)/build.tmp/joeis.jar"
PAREFL=irvine.oeis.ParameterReflector
D=0
#========
# rebuild all lists
# Caution: the ordering below matters!
all: \
	clean \
	#
	wc -l    *.txt
#========
clean:
	# rm *.tmp || :
#----
egfsi_old: egfsi_old1 egfsi_old2 egfsi_old3
egfsi_old1: # align offset and expression
	cut -f1-3,5-10 egfsi.2021-12.man \
	| perl -ne 's{ }{}g; s{arc}{a}g; my @f = split(/\t/); if (length($$f[3]) == 0) { $$f[3] == $$f[4]; } '\
	' splice(@f, 4, 16); $$f[1] = "egf"; if (length($$f[1]) > 0 && length($$f[3]) > 0) { print join("\t", @f) . "\n"; }' \
	>        $@.tmp
	head -n4 $@.tmp
	wc -l    $@.tmp
	cp -v    $@.tmp ../egfsi_old.txt
egfsi_old2: # convert to postfix and back, compare
	fixpost   -ci 1 egfsi_old1.tmp | postfix -ci 1 \
	>        $@.tmp
	head -n4 $@.tmp
	wc -l    $@.tmp	
	diff -y -w160 --suppress-common-lines egfsi_old1.tmp $@.tmp \
	| tee    $@.log
egfsi_old3:
	fixpost  -ci 1 -co 2 egfsi_old1.tmp \
	| gawk -e '{ print $$1 "\tpolyx\t0\t\"[1]\"\t\"" $$5 "\"\t0\t1\t" $$4 }' \
	| perl -pe 's{\,(\d+)\,\^}{\,\^$$1}g; s{\^(\D)}{pow$$1}g; s{arc}{a}g;' \
	>        $@.txt
	head -n4 $@.txt
	wc -l    $@.txt
#----
# evaluate all imports of "group.PolynomialRing*"
polyring: polyring1 polyring2 polyring3 polyring4
polyring1: # grep on server and extract aseqno_s
	# on acrux: cd joeis ; find src -name "A??????.java" | xargs -l grep -H "group.PolynomialRing" | tee polyring.tmp
	scp gfis@acrux:~/work/gits/joeis/polyring.tmp .
	cat polyring.tmp \
	| perl -ne 'if (m{\/(A\d{6})\.}) { print "$$1\n"; } '\
	| sort | uniq \
	>        $@.tmp
	tail -n2 $@.tmp
	wc -l    $@.tmp
polyring2: # load into seq
	cd ../.. ; make seq LIST=parms/gf/polyring1.tmp
polyring3: # attach superclasses and names
	$(DBAT) "SELECT s.aseqno, j.superclass, n.name \
	  FROM seq s, joeis j, asname n \
	  WHERE s.aseqno = j.aseqno \
	    AND j.aseqno = n.aseqno \
	  ORDER BY 1" \
	| tr -d "\r" | endirect | perl -pe 's{\A.}{A}; ' \
	>        $@.tmp
	tail -n2 $@.tmp
	wc -l    $@.tmp
polyring4: # extract "expansion of" or "(e.)g.f."
	grep -Pi "(Expansion of|(e\.)?g\.f\.)" polyring3.tmp \
	| grep -vi "triang" \
	| sed -e "s/Series expansion of the exponential generating function//" \
	      -e "s/Expansion of//i" \
	      -e "s/=\.*//" \
	>        $@.tmp
	tail -n8 $@.tmp
	wc -l    $@.tmp
	
