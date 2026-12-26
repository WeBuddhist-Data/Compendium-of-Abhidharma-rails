use utf8; use open qw(:std :utf8);
use Encode;
my $re = decode('utf8',$ARGV[0]); my $len=$ARGV[1]||300;
open my $f,'<:utf8','c.md' or die; my $n=0;
while(<$f>){ $n++; while(/($re)/g){ my $p=pos(); print "$n: ",substr($_,$-[1],$len),"\n"; } }
