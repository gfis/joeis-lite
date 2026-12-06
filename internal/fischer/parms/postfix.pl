#!perl

# Create a postfix (RPN) string from an expression with parentheses.
# @(#) $Id$
# 2026-12-06: with unary "-"; *YB=80
# 2026-12-04, Georg Fischer: copied from OEIS-mat/scripts/postfix.pl; *ET,*US
#
#:# Usage:
#:#   perl postfix.pl [-d debug] [-p priofile] [-cs source_column] [-ct target_column] [-s sep] \
#:#       {-to|-from} infile.seq4 > outfile.seq4
#:#   -d  mode       0=no debugging output, 1=some, 2= more
#:#   -cs source column (default: 1 = $(PARM1)
#:#   -ct target column (default: cs + 1)
#:#   -p  file from where to read priorities (oper, prio) of operators and/or number of arguments of functions (fname, narg)
#:#   -s  separator for target postfix strings
#--------------------------------------------------------
use strict;
use integer;
use warnings;
my ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst) = localtime (time);
my $timestamp = sprintf ("%04d-%02d-%02d %02d:%02d:%02d", $year + 1900, $mon + 1, $mday, $hour, $min, $sec);
$timestamp = sprintf ("%04d-%02d-%02d", $year + 1900, $mon + 1, $mday);

my $MAX_PRIO = 2906;
my $debug = 0;
if (0 && scalar(@ARGV) == 0) {
    print `grep -E "^#:#" $0 | cut -b3-`;
    exit;
}
my $src_col = 1; # = $(PARM1)
my $tar_col = $src_col + 1;
my $sep     = ",";  # separator for postfix strings
my $dir     = "to";
my %prios = # defaults for priority of operators
  ( "("  ,  $MAX_PRIO
  , "^"  ,  6
  , "*"  ,  5
  , "/"  ,  5
  , "+"  ,  4
  , "-"  ,  4
  , "-." ,  4 # unary "-"
  , "<"  ,  3
  , ">"  ,  3
  , "neg",  1
  , "exp",  1
  );
my %fargs = # defaults for number of arguments of (alphabetic) functions
  ( "neg",      1
  , "abs",      1
  , "dif",      1
  , "diff",     1
  , "eta",      1
  , "exp",      1
  , "int",      1
  , "inv",      1
  , "lambertW", 1
  , "log",      1
  , "rev",      1
  , "sqrt",     1

  , "cos",      1
  , "cot",      1
  , "csc",      1
  , "sec",      1
  , "sin",      1
  , "acos",     1
  , "acot",     1
  , "acsc",     1
  , "asec",     1
  , "asin",     1
  , "atan",     1
  , "cosh",     1
  , "coth",     1
  , "csch",     1
  , "sech",     1
  , "sinh",     1
  , "acosh",    1
  , "acoth",    1
  , "acsch",    1
  , "asech",    1
  , "asinh",    1
  , "atanh",    1

  , "agm",      2
  , "pow",      2
  );

while (scalar(@ARGV) > 0 and ($ARGV[0] =~ m{\A[\-\+]})) {
    my $opt = shift(@ARGV);
    if (0) {
    } elsif ($opt  =~ m{d}) {
        $debug     = shift(@ARGV);
    } elsif ($opt  =~ m{cs}) {
        $src_col   = shift(@ARGV);
        $tar_col   = $src_col + 1;
    } elsif ($opt  =~ m{ct}) {
        $tar_col   = shift(@ARGV);
    } elsif ($opt  =~ m{from}) {
        $dir       =   "from";
    } elsif ($opt  =~ m{p}) {
        &read_prios(shift(@ARGV));
    } elsif ($opt  =~ m{to}) {
        $dir       =   "to";
    } elsif ($opt  =~ m{s}) {
        $sep       = shift(@ARGV);
    } else {
        die "invalid option \"$opt\"\n";
    }
} # while $opt

my ($aseqno, $callcode, @parms);
# while (<>) {
while (<DATA>) {
    s{\s+\Z}{}g; # chompr
    ($aseqno, $callcode, @parms) = split(/\t/);
    if ($debug >= 1) {
        print "----\n# $_\n";
    }
    my $source = $parms[$src_col];
    if ($dir =~ m{to}) {
        $parms[$tar_col] = join(",", &parse(&tokenize($source)));
    } else {
        $parms[$tar_col] = &generate(split(/$sep/, $source));
    }
    print join("\t", $aseqno, $callcode, @parms) . "\n";
} # while <>
#----
sub tokenize() {
    my ($source) = @_;
    $source =~ s{ }{}g;  # remove all spaces
    # some polishing:
    $source = "($source)"; # enclose in "(...)" for unary "-" test
    $source =~ s{arc}{a}g; # arctan -> atan
    $source =~ s{(\d+)([a-zA-Z])}{$1\*$2}g; # insert "*": 2n -> 2*n
    $source =~ s{\(\+}{\(}g;    # remove unary "+"
    $source =~ s{\(\-}{\(0\-}g; # unary "-" -> "(0-"
    my @parts = split(/(\w+)/, $source);
    my @tokens;
    foreach my $part (@parts) {
        if ($part =~ m{\w}) {
            push(@tokens, $part);
        } else {
            push(@tokens, split(//, $part));
        }
    } # foreach $part
    return @tokens;
} # tokenize
#----
sub parse {
    my @tokens = @_;
    if ($debug >= 1) {
        print "# $aseqno\ttokens = " . join(" ", @tokens) . "\n";
    }
    my @result = ();
    my @stack  = ();
    my $top    = -1;
    my $old_token = "";
    my $token  = "";
    for (my $it = 0; $it < scalar(@tokens); $it ++) {
        $old_token = $token;
        $token = $tokens[$it];
        if ($token eq " ") { # ignore spaces
        } elsif ($token =~ m{\A\w+\Z}) { # append variable or function names and numbers to the result
            if ($it < scalar(@tokens) - 1 && $tokens[$it + 1] eq "(") { # function name, before "("
                push(@stack, $token); $top ++;
            } elsif ($token eq "0" && $tokens[$it + 1] eq "-") {
                $tokens[$it + 1] = "-.";
                # push(@result, ""); # instead of "0"
            } else { # variable name or number
                push(@result, $token);
            }
        } elsif ($token eq ",") { # pop until "(" or stack empty
            while (scalar(@stack) > 0 && $stack[$top] ne "(") {
                my $op1 = pop(@stack); $top --;
                push(@result, $op1);
            }
        } elsif ($token eq "(") { # push "("
            push(@stack, $token); $top ++;
        } elsif ($token eq ")") { # ")" - pop down to "("
            while (scalar(@stack) > 0 && $stack[$top] ne "(") {
                my $op1 = pop(@stack); $top --;
                push(@result, $op1);
            }
            if ($top >= 0 && $stack[$top] eq "(") {
                pop(@stack); $top --;
                if ($top >= 0 && defined($fargs{$stack[$top]})) { # is a function name
                    my $op2 = pop(@stack); $top --;
                    push(@result, $op2);
                }
            } else {
                print "missing corresponding \"(\"\n";
                last;
            }
        } else { # $token should be an operator with 2 arguments
            my $op1 = $token;
            if (defined($prios{$op1})) { # known operator
                my $prio1 = $prios{$op1};
                my $op2 = "";
                while ($top >= 0 && $stack[$top] ne "(" && $prios{$stack[$top]} >= $prio1) {
                    $op2 = pop(@stack); $top --;
                    push(@result, $op2 eq "-." ? "neg" : $op2);
                } # while
                push(@stack, $op1 eq "-." ? "neg" : $op1); $top ++;
            } else {
                print "wrong operator \"$token\"\n";
                last;
            }
        }
        if ($debug >= 2) {
            print "# token $token\t stack[0..$top]: " . join(";", @stack) . "\t\tresult: " . join(",", @result) . "\n";
        }
    } # for $it
    while ($top >= 0) {
        push(@result, $stack[$top --]);
    }
    return @result;
} # sub parse
#----
sub generate {
    my @tokens = @_;
    if ($debug >= 1) {
        print "# $aseqno\ttokens = " . join(" ", @tokens) . "\n";
    }
    my $result     = "";
    my @oper_stack = ();
    my @prio_stack = ();
    my $top        = -1;
    my $old_token  = "";
    my $token      = "";
    for (my $it = 0; $it < scalar(@tokens); $it ++) {
        $old_token = $token;
        $token = $tokens[$it];
        if ($token =~ m{\A *\z}) { # ignore empty/spaces - should not happen
        } elsif ($token =~ m{\A\w+\Z}) { # number, variable or function name
            if (defined($fargs{$token})) { # function: pop the parameters, build the function call and push it
                my $argno = $fargs{$token};
                my $list = pop(@oper_stack) . ")"; pop(@prio_stack); $top --; # at least 1 argument
                while (-- $argno > 0) { # prepend additional arguments
                    $list = pop(@oper_stack) . ", $list"; pop(@prio_stack); $top --;
                }
                push(@oper_stack, "$token($list"); push(@prio_stack, $MAX_PRIO); $top ++;
            } else { # variable name or number
                push(@oper_stack, "$token");       push(@prio_stack, $MAX_PRIO); $top ++;
            }
        } else { # $token is an operator with 2 arguments
            my $op = $token;
            if (defined($prios{$op})) { # known operator
                my $prio_op = $prios{$op};
                my $opnd2 = pop(@oper_stack);
                my $prio2 = pop(@prio_stack); 
                $top --;
                my $opnd1 = pop(@oper_stack); 
                my $prio1 = pop(@prio_stack);
                $top --; 
                my $expr  = "$opnd1$op$opnd2";
                if ($debug >= 2) {
                    print "# $aseqno opnd1=$opnd1.$prio1 opnd2=$opnd2.$prio2\n";
                }
                push(@oper_stack, $expr); push(@prio_stack, $prio_op); $top ++;
            } else {
                print "# wrong operator \"$token\"\n";
                last;
            }
        }
        if ($debug >= 2) {
            print "# token $token\t stack[0..$top]: " . join(";", @oper_stack) . " prios=" . join(".", @prio_stack) . "\n";
        }
    } # for $it
    return $oper_stack[$top];
} # sub generate
#----
sub read_prios() {
    my ($filename) = @_;
    %prios = ("(", 2906); # parentheses always have the highest priority
    open(PRI, "<", $filename) or die("cannot read $filename");
    while (<PRI>) {
        s/\s+\Z//; # chompr
        s/^\s+//;  # remove leading whitespace
        my ($key, $value) = split(/ +/); # split on spaces
        if ($key !~ m{[a-z]}) {
            $prios{$key} = $value;
        } else { # with lowercase letter
            $fargs{$key} = $value;
        }
    } # while <PRI>
    close(PRI);
} # read_prios
__DATA__
A316778	egf	0	exp(exp(2*x)/2 - x^2 - 1/2)	2,x,*,exp,2,/,x,2,^,-,1,2,/,-,exp
A319360	egf	0	(1 + x)*exp(log(1 + x)^2/2)	1,x,+,1,x,+,log,2,^,2,/,exp,*
A320329	egf	0	1/sqrt(1 - 4*x) + exp(x)*(1 + x) + 1/(2*x - 1)	1,1,4,x,*,-,sqrt,/,x,exp,1,x,+,*,+,1,2,x,*,1,-,/,+
A323296	egf	0	exp(-x^2/2 - x^3/3 + 5*x^4/24 + x^2*exp(x)/2)	x,2,^,2,/,x,3,^,3,/,-,5,x,4,^,*,24,/,+,x,2,^,x,exp,*,2,/,+,neg,exp
A308520	egf	0	exp(-x)*(1 + x + x^2/2)*(sec(x) + tan(x))	x,neg,exp,1,x,+,x,2,^,2,/,+,*,x,sec,x,tan,+,*
A309878	egf	0	-exp(x)*(-x + 2*sin(x))	x,exp,x,2,x,sin,*,+,neg,*,neg
