#!perl

# Create a postfix (RPN) string from an expression with parentheses.
# @(#) $Id$
# 2026-12-04, Georg Fischer: copied from OEIS-mat/scripts/postfix.pl; *ET,*US
#
#:# Usage:
#:#   perl parse_postfix.pl [-d debug] [-cc callcode] [-cs source_column] [-ct target_column] infile.seq4 > outfile.seq4
#:#   -d  mode       0=no debugging output, 1=some, 2= more
#:#   -cs source column (default: 1 = $(PARM1)
#:#   -ct target column (default: cs + 1)
#:#   -nc            do not overwrite if already#
#--------------------------------------------------------
use strict;
use integer;
use warnings;
my ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst) = localtime (time);
my $timestamp = sprintf ("%04d-%02d-%02d %02d:%02d:%02d", $year + 1900, $mon + 1, $mday, $hour, $min, $sec);
$timestamp = sprintf ("%04d-%02d-%02d", $year + 1900, $mon + 1, $mday);

my $debug = 0;
if (0 && scalar(@ARGV) == 0) {
    print `grep -E "^#:#" $0 | cut -b3-`;
    exit;
} 
# my $callcode = "dummy";
my $src_col = 1;
my $tar_col = $src_col + 1;
my $sep        = ",";  # separator for postfix strings
while (scalar(@ARGV) > 0 and ($ARGV[0] =~ m{\A[\-\+]})) {
    my $opt = shift(@ARGV);
    if (0) {
    } elsif ($opt  =~ m{d}) {
        $debug     = shift(@ARGV);
#   } elsif ($opt  =~ m{cc}) { 
#       $callcode  = shift(@ARGV);
#:#   -cc target callcode
    } elsif ($opt  =~ m{cs}) { 
        $src_col   = shift(@ARGV);
        $tar_col   = $src_col + 1;
    } elsif ($opt  =~ m{ct}) { 
        $tar_col   = shift(@ARGV);
    } else {
        die "invalid option \"$opt\"\n";
    }
} # while $opt

my %prios = 
  ( "("  , 2906
  , "^"  ,  6
  , "*"  ,  5
  , "/"  ,  5
  , "+"  ,  4
  , "-"  ,  4
  , "-." ,  4 # unary "-"
  , "<"  ,  3
  , ">"  ,  3
  );

my ($aseqno, $callcode, @parms);
# while (<>) {
while (<DATA>) {
    s{\s+\Z}{}g; # chompr
    ($aseqno, $callcode, @parms) = split(/\t/);
    my $source = "(" . $parms[$src_col] . ")"; # enclose in "(...)" for unary "-" test
    $source =~ s{ }{}g;  # remove all spaces 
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
    }
    my @output = &parse(@tokens);
    $parms[$tar_col] = join(",", @output);
    print join("\t", $aseqno, $callcode, @parms) . "\n";
} # while <>
#----
sub parse {
    my @tokens = @_;
    if ($debug >= 1) {
        print "----\n# $aseqno\ttokens = " . join(" ", @tokens) . "\n";
    }
    my @result = ();
    my @stack = ();
    my %functions = (); # map name -> number of arguments (later; now 1)
    my $top = -1;
    my $old_token = "";
    my $token = "";
    for (my $it = 0; $it < scalar(@tokens); $it ++) {
        $old_token = $token; 
        $token = $tokens[$it];
        if ($token eq " ") { # ignore spaces
        } elsif ($token =~ m{\A\w+\Z}) { # append names and numbers to the result
            if ($it < scalar(@tokens) - 1 && $tokens[$it + 1] eq "(") { # function name, before "("
                push(@stack, $token); $top ++;
                $functions{$token} = 1;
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
                if ($top >= 0 && defined($functions{$stack[$top]})) { # is a function name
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
            print "# token $token\t stack[0..$top]: " . join(" ", @stack) . "\t\tresult: " . join(",", @result) . "\n";
        }
    } # for $it
    while ($top >= 0) {
        push(@result, $stack[$top --]);
    }
    return @result;
} # sub parse
__DATA__
A316778	egf	0	exp(exp(2*x)/2 - x^2 - 1/2)	2,x,*,exp,2,/,x,2,^,1,2,/,-,-,exp
A319360	egf	0	(1 + x)*exp(log(1 + x)^2/2)	1,x,+,1,x,+,log,2,^,2,/,exp,*
A320329	egf	0	1/sqrt(1 - 4*x) + exp(x)*(1 + x) + 1/(2*x - 1)	1,1,4,x,*,-,sqrt,/,x,exp,1,x,+,*,1,2,x,*,1,-,/,+,+
A323296	egf	0	exp(-x^2/2 - x^3/3 + 5*x^4/24 + x^2*exp(x)/2)	x,2,^,2,/,x,3,^,3,/,5,x,4,^,24,/,*,x,2,^,x,exp,2,/,*,+,+,-,-,exp
A308520	egf	0	exp(-x)*(1 + x + x^2/2)*(sec(x) + tan(x))	x,exp,1,x,x,2,^,2,/,+,+,x,sec,x,tan,+,*,*
A309878	egf	0	-exp(x)*(-x + 2*sin(x))	x,exp,x,2,x,sin,*,+,-,*
