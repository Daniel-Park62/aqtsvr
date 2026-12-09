#!/usr/bin/perl

# AQT CONVERT

use strict;
use Getopt::Std ;
use bytes ;
use File::Spec;
use File::Find;
use Time::Piece;

use constant {NL => "\n",TAB => "\t"} ;

my %myopts = () ;

sub Usage {
  die <<"END" ;
    사용법 : $0  -o 결과파일 -a YYYYMMDD -e fillter input dir
        -e : 파일명 fillter
END

}

sub parse_arg {
  getopts("ha:o:e:", \%myopts) || Usage ;
  Usage if ($myopts{h});
  die "-o 출력파일을 지정하세요." unless $myopts{o} ;
}

sub get_date {
  my $dt = `date +"%F %R"` ;
  chomp $dt ;
  return $dt ;
}

parse_arg() ;
my $target_dt = Time::Piece->strptime($myopts{a}, "%Y%m%d");
print "파싱된 날짜: $target_dt\n";
my $func = \&file_anal ;
my $pwd = qx(pwd);
chomp $pwd ;

my @tdir = <@ARGV> ;
if ( ! -d $tdir[0] ) {
  print SRDERR "INPUT DIR Check !\n" ;
  exit ;
}
open (my $FE,">","$0_$$.err") || die "$?" ;

open (my $FO, ">", $myopts{o} ) || die "$? $myopts{o}";

print "** Start job ", get_date,"**\n" ;
find( { wanted => $func}, @tdir) ;
print "## End job ", get_date,"**\n" ;
close $FE ;
close $FO ;

sub file_anal{
    chomp ;
    if ( -d ) {
      print " ## Dir : $_\n";
      if ( /(\.vscode|\.git|node_modules)$/ ) {
        $File::Find::prune = 1;
      } 
      return ;
    }
    return if ( $_ !~ $myopts{e} ) ;
    return unless -f ;
    return unless -T ;
    my $mtime = (stat($_))[9] ;
    next if $mtime < $target_dt ;
    print "$_ : writeing..\n" ;
    open(my $FI,"<",$_) || print STDERR "$? $_\n" && return ;

    print $FO "@@@ $File::Find::name\n";
    local $/ ;
    my $content=<$FI>;
    close $FI ;
    print $FO $content ;
    print $FO "\$\$\$###\n" ;
    print $_, " END\n";
}
