#!/usr/bin/perl

use strict;
use warnings;
use Getopt::Std ;

use File::Basename;
use File::Path qw(make_path);

my %myopts = () ;

sub Usage {
  die <<"END" ;
    사용법 : $0  -r 결과파일 -e fillter output-dir
        -e : 파일명 fillter
END

}

sub parse_arg {
  getopts("hr:e:", \%myopts) || Usage ;
  Usage if ($myopts{h});
  die "-r 결과파일을 지정하세요." unless $myopts{r} ;
}
parse_arg() ;

my $input_file = $myopts{r} ;

print "입력 파일: $input_file\n" ;
my $output_dir = $ARGV[0] or parse_arg();
make_path($output_dir) unless -d $output_dir;

# :raw 모드로 열기 (인코딩 변환 및 줄바꿈 자동 변환 방지)
open(my $in_fh, '<:raw', $input_file) 
    or die "파일을 열 수 없습니다 '$input_file': $!";

chdir $output_dir or die "디렉토리 변경 실패: $!";

my $out_fh;

while (my $line = <$in_fh>) {
    # 시작 구분자: '@@@ 파일명' (\r\n 포함 공백 제거)
    if ($line =~ /^\@\@\@\s+(.+?)\s*$/) {
        my $new_filename = $1;
        
        close($out_fh) if defined $out_fh;
        
        my $dir = dirname($new_filename);
        make_path($dir) unless -d $dir;
        
        # 출력 파일도 :raw 모드로 열기
        open($out_fh, '>:raw', $new_filename) 
            or die "파일을 생성할 수 없습니다 '$new_filename': $!";
            
        print "생성 시작: $new_filename\n";
    }
    # 종료 구분자: '$$$###'
    elsif ($line =~ /(.*)\$\$\$\#\#\#\s*$/) {
        if (defined $out_fh) {
            print $out_fh $1 if defined $1;
            close($out_fh);
            undef $out_fh;
            print "저장 완료.\n";
        }
    }
    # 내용 기록
    else {
        print $out_fh $line if defined $out_fh;
    }
}

close($out_fh) if defined $out_fh;
close($in_fh);

print "모든 작업이 끝났습니다!\n";
