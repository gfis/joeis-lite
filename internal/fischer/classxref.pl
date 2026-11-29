#!perl

# classxref.pl - read a number of Java class file names and generate XREF info from the binary class files
# 2026-11-01, Georg Fischer
#
#:# Usage:
#:#     perl classxref.pl names.lst > output
#-----------------------------------------------
use strict;
use integer;
my ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday) = gmtime (time);
my $utc_stamp = sprintf ("%04d-%02d-%02dT%02d:%02d:%02d\z"
        , $year + 1900, $mon + 1, $mday, $hour, $min, $sec);

my $buffer; # contains the whole file
my $filesize  = 0; # file size in bytes from the operating system
my $access;

my ($line);
my $debug = 0;

my ($aseqno, $callcode, $offset, $discr, $polar, $ax2, $bxy, $cy2, $superclass, $name, @rest);

#while (<>) {
while (<DATA>) {
    $line = $_;
    $line =~ s{\s+\Z}{}; # chompr 
    my $file = $line;
    &read_file($file);
    my @anos = ($buffer =~ m{irvine\/oeis\/a\d\d\d\/(A\d{6})}g);
    print join("\t", $file, @anos);
} # while <>
#----------------------
sub read_file { # returns in global $access, $buffer, $filesize
    my ($filename) = @_;
    my $read_len = 100000000; # 100 MB
    if ($debug > 0) {
        print STDERR "read_file \"$filename\", $read_len bytes\n";
    }
    open(FIL, "<", $filename) or die "cannot read $filename\n";
    my ($dev, $ino, $mode, $nlink, $uid, $gid, $rdev, $size, $atime
        , $mtime, $ctime, $blksize, $blocks) = stat(FIL);
    ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday) = gmtime ($mtime);
    $access = sprintf ("%04d-%02d-%02d %02d:%02d:%02d"
        , $year + 1900, $mon + 1, $mday, $hour, $min, $sec); # in UTC: "2019-01-23 08:07:00"
    read(FIL, $buffer, $read_len); # 100 MB, should be less than 10 MB
    $filesize = $size;
    close(FIL);
} # read_file
#---------------------------
__DATA__
../../target/WEB-INF/classes/irvine/oeis/a137/A137332.class 
