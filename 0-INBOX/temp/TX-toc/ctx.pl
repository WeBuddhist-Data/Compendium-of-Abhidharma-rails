use strict; use warnings; use utf8; use open qw(:std :utf8);
open my $h,'<:utf8','c.md' or die; my @src=<$h>; close $h; open $h,'<:utf8','log.txt' or die;
while(<$h>){ next unless /^NOT IN SOURCE (\S+) L(\d+) (.*)$/; my ($num,$l,$t)=($1,$2,$3); my @s=grep {length} split /[་།\s]+/,$t; my $text=join('',@src[($l>6?$l-7:0)..($l+3<$#src?$l+3:$#src)]);
  my ($best,$pos,$len)=(0,-1,0); for my $i (0..$#s){ for(my $j=$#s;$j>=$i+1;$j--){ my $k=join '་',@s[$i..$j]; my $p=index($text,$k); if($p>=0 && $j-$i+1>$best){ $best=$j-$i+1; $pos=$p; $len=length $k; last } } }
  my $snip= $pos<0?'-':substr($text,$pos>70?$pos-70:0,$len+130); $snip=~s/\s+/ /g; print "$num L$l [$t]\n     … $snip\n" }
