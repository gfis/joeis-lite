#!perl

# Extract rseqnos and append them to the polys parameter in the seq4 record
# 2025-06-07, Georg Fischer
use strict;
use integer;
use warnings;

while(<DATA>) {
    s/\s+\Z//; # chompr
    my              ($aseqno, $cc, $offset1, $polys, $postfix, $dist, $gftype, $rest) = split(/\t/);
    $polys =~ s{\"\Z}{};
    my @rnos = ($rest =~ m{[B-Z]\d{6}}g);
    foreach my $rseqno (@rnos) {
        $polys .= ",A" . substr($rseqno, 1) . "!";
    }
    $polys .= "\""; 
    $rest =~ s{where}{\t};
    $rest =~ s{is the e\.g\.f\. for}{\=};
    print join("\t", $aseqno, $cc, $offset1, $polys, $postfix, $dist, $gftype, $rest) . "\n";
}
__DATA__
A292760	polyx	0	"[1]"	"x,S,"	0	1	Expansion of e.g.f. (tan x + sec x)*(E.g.f. for J000738).
A292761	polyx	0	"[1]"	"x,S,"	0	1	Expansion of e.g.f. (tan x + sec x)^2*(E.g.f. for J000738).
A295812	polyx	0	"[1]"	"x,S,"	0	1	G.f. A(x) satisfies: G(A(x)) = exp(x), where G(x) equals the e.g.f. of J296170.
A295812	polyx	0	"[1]"	"x,S,"	0	1	G.f. is the series reversion of the logarithm of the e.g.f. of J296170.
A302197	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. is also the log of e^x times the e.g.f. of J005043. - _Tom Copeland_, Jun 26 2023
A302200	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. = exp (e.g.f. for Ramanujan tau function J000594).
A302201	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp (e.g.f. for the "cusp form" J002408).
A304911	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(J030019(x) - x - 1) where J030019(x) is the e.g.f. of J030019.
A306445	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(x) + exp(x)^2*B(exp(x)-1) where B(x) is the e.g.f. for J001035
A307567	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: g(g(x) - 1), where g(x) = e.g.f. of J005651.
A307568	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: g(g(x) - 1), where g(x) = e.g.f. of M007837.
A308392	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(-x)*g(x)^2, where g(x) = e.g.f. of M005388.
A308461	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(-x*(1 + x))*g(x)^2, where g(x) = e.g.f. of M005388.
A322751	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 1 + log(B(x)) where B(x) is the e.g.f. of J000316
A324305	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. at y = 1: A(x,y=1) = x*G(x)^2, where G = 1 + x*G(x)^3 is the g.f. of D001764.
A324956	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. at y = 1: A(x,y=1) = x*G(x)^3, where G(x) = 1 + x*G(x)^4 is the g.f. of J002293.
A324958	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. at y = 1: A(x,y=1) = x*G(x)^4, where G(x) = 1 + x*G(x)^5 is the g.f. of J002294.
A331577	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: f(x) - x*(1 + f(x) + f(x)^2/2), where f(x) is the e.g.f. of J000169. - _Andrew Howroyd_, Jan 23 2020
A332779	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(x)*exp(c(x) - t(x) )*(t(x) - x) where c(x) is the e.g.f. for M001187 and t(x) is the e.g.f. for J000272.
A335356	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 1/(1-log(g(x))), where g(x) is the e.g.f. for J006125.
A335378	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: Integral [d/dx log(g(x))]/(1 - log(g(x))) dx, where g(x) is the e.g.f. for J006125.
A339299	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: B(x)^2/(1 + B(x)) where B(x) is the e.g.f. of J339301.
A339299	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: B(log(1+x)) where x + B(x) is the e.g.f. of J058349.
A339300	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: B(x)/(1 + B(x)) where B(x) is the e.g.f. of J339301.
A339300	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: B(log(1+x)) where B(x) is the e.g.f. of J048174.
A343882	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: A(x + exp(x) -1)^y where A(x) is the e.g.f. for J001035.
A354439	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: A(x)/B(x) where A(x) is the e.g.f. for J002416 and B(x) is the e.g.f. for M003024.
A354610	polyx	0	"[1]"	"x,S,"	0	1	e.g.f. exp(f(x) - 1) where f(x) = (1 - x)^x = e.g.f. for J007114.
A354612	polyx	0	"[1]"	"x,S,"	0	1	e.g.f. exp(f(x) - 1) where f(x) = (1 + x)^x = e.g.f. for J007113.
A354847	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: A(x)*exp(x) where A(x) is the e.g.f. for J001035.
A360718	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 2(exp(x * c'(x)/2) - 1) exp(c(x)) exp(x) + exp(c(x))*(x exp(x))' where c(x) is the e.g.f. for J002031.
A361354	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(B(x)) where B(x) is the e.g.f. of J007834.
A362226	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp((u-1)*S(z))*D(z) where S(z) is the e.g.f. for J003030 and D(z) is the e.g.f. for J053763.
A362820	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: (1 - x)^2 * exp(x) * B(x) where B(x) is the e.g.f. of J053529.
A365593	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: D(exp(x)-1+x) where D(x) is the e.g.f. for M003024.
A366218	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(p(x)-1) where p(x) is the e.g.f. for J070322.
A366350	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 1/(1-(s(2x)-1)) where s(x) is the e.g.f. for J003030.
A366396	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: p(s(2x)-1) where p(x) is the e.g.f. for J001025 and s(x) is the e.g.f. for J003030.
A367869	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(B(x) - x - 1) where B(x) is the e.g.f. of J129271. - _Andrew Howroyd_, Dec 30 2023
A369140	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(-x)*exp(3*T(x)/2 - 3*T(x)^2/4)/sqrt(1-T(x)), where T(x) is the e.g.f. of J000169. - _Andrew Howroyd_, Feb 02 2024
A369397	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: exp(s(2x)-x) where s(x) is the e.g.f. for J003030.
A369776	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: p(exp(y*x) - 1)*p(x) where p(x) is the e.g.f. for J001035.
A369778	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: p(exp(x) - 1)*p(x) where p(x) is the e.g.f. for J001035.
A370208	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 2(exp(y*x*c'(x)/2)-1)*exp(c(x))*exp(x) + exp(c(x))*(y*x*exp(x) + exp(x)) where c(x) is the e.g.f. for J002031.
A372153	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. for T(n,1): f(x)*g(x) where f(x) is the e.g.f. for J001858 and g(x) is the e.g.f. for J057500.
A372193	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: B(x)*C(x) where B(x) is the e.g.f. of J057500 and C(x) is the e.g.f. of J001858. - _Andrew Howroyd_, Jul 31 2024
A374917	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 1/G'(x) where G(x) is the e.g.f. of F000045.
A377104	polyx	0	"[1]"	"x,S,"	0	1	E.g.f. A(x) satisfies [x^n] A(x)^J003057(n) = 0 for n >= 2, where J003057 is "n appears n-1 times."
A377763	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: 1/(1-T(x))*exp(T(x)-x+y*x) where T(x) is the e.g.f. for J000169.
A378324	polyx	0	"[1]"	"x,S,"	0	1	E.g.f.: (exp(B(x)-T(x))-(B(x)-T(x))-1)*exp(T(x)-1) where B(x) is the e.g.f. of M001187 and T(x) is the e.g.f. of J000272. - _Andrew Howroyd_, Nov 26 2024
A379168	polyx	0	"[1]"	"x,S,"	0	1	Square array A(n,k), n >= 0, k >= 0, read by antidiagonals downwards, where column k is the expansion of e.g.f. B(x)^k, where B(x) is the e.g.f. of J140049.
A380057	polyx	0	"[1]"	"x,S,"	0	1	(3) A(x) = exp( L(x) ), where L(x) = Series_Reversion( (exp(x) - 1)/cos(x) ) is the e.g.f. of J380055.
A380178	polyx	0	"[1]"	"x,S,"	0	1	Square array A(n,k), n >= 0, k >= 0, read by antidiagonals downwards, where column k is the expansion of e.g.f. B(x)^k, where B(x) is the e.g.f. of J162659.
A380556	polyx	0	"[1]"	"x,S,"	0	1	(3) A(x) = exp( L(x) ), where L(x) = Series_Reversion( (exp(x) - 1)/cos(2*x) ) is the e.g.f. of J380555.
A381361	polyx	0	"[1]"	"x,S,"	0	1	(12) A(x) = B(2*x)^(1/2) where B(x) is the e.g.f. of J381360.
