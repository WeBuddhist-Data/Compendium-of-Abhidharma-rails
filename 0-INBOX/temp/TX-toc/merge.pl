# usage: perl merge.pl [--write]   (run inside TX-toc)
use strict; use warnings; use utf8; use open qw(:std :utf8);
my $write=grep {$_ eq '--write'} @ARGV;
sub syl { my $t=shift; return grep {length} split /[་།༎༑\s]+/, $t }
sub norm { return join '་', syl($_[0]) }
sub sim { my %a; $a{$_}++ for syl($_[0]); my @b=syl($_[1]); my $c=0; for(@b){ if($a{$_}){$c++;$a{$_}--} } my $n=syl($_[0])+@b; return $n? 2*$c/$n : 0 }
my $root={kids=>[],t=>'ROOT',part=>0};
my %start=(1=>1,2=>301,3=>571,4=>856,5=>1161,6=>1477);
my @log;
sub desc { my $n=shift; return map {($_,desc($_))} @{$n->{kids}} }
for my $p (1..6){ open my $h,'<:utf8',"p$p.tsv" or do { print "missing p$p\n"; next }; my @stack=($root); my %used; my ($app,$mat,$ln)=(0,0,0);
  while(<$h>){ s/\r?\n\z//; s/^\x{FEFF}//; next unless /\S/; $ln++; my ($d,$l,$t,$dec,$flag,$note)=split /\t/; unless(defined $t && $d=~/^\d+$/ && $l=~/^L?\d+/){ push @log,"bad row p$p:$ln $_"; next }
    ($l)=$l=~/(\d+)/; $t=~s/^\s+|\s+$//g; $dec//='-'; $flag//='ok'; $note//='';
    if($d>@stack){ push @log,"depth jump p$p:$ln L$l d=$d $t"; $d=@stack }
    my $par=$stack[$d-1]; my $ctx=$flag eq 'ctx';
    my @cand=grep { !$used{$_} && $_->{part}<$p && ($ctx || $_->{note}=~/later/ || !@{$_->{kids}}) } @{$par->{kids}};
    my ($m)=grep { norm($_->{t}) eq norm($t) && $_->{note}=~/later/ } @cand;
    ($m)=grep { norm($_->{t}) eq norm($t) } @cand unless $m;
    unless($m){ my @s=sort { sim($b->{t},$t)<=>sim($a->{t},$t) } grep { $ctx || $_->{note}=~/later/ } @cand; $m=$s[0] if @s && sim($s[0]{t},$t)>=0.6 }
    if($ctx && !$m){ my @s=sort { sim($b->{t},$t)<=>sim($a->{t},$t) } grep { !$used{$_} && $_->{l}==$l && sim($_->{t},$t)>=0.35 } @{$par->{kids}}; $m=$s[0] }
    if($ctx && !$m){ my @all=grep { !$used{$_} } desc($par); my @s=grep { norm($_->{t}) eq norm($t) } @all; @s=grep { sim($_->{t},$t)>=0.6 && $_->{l}==$l } @all unless @s; $m=$s[-1];
      if($m){ push @log,"ctx found deeper p$p d=$d L$l $t" } }
    if($m){ $mat++; $used{$m}=1;
      if(!$ctx){ $m->{l}=$l; $m->{dec}=$dec if $dec ne '-'; $m->{flag}=$flag unless $flag eq 'ok' && $m->{flag} eq 'check'; $m->{note}=$note; $m->{part}=$p; push @log,"merged p$p L$l '$t' into '$m->{t}'" if norm($m->{t}) ne norm($t) }
      else { $m->{dec}=$dec if $m->{dec} eq '-' } }
    else { $m={t=>$t,l=>$l,dec=>$dec,flag=>($ctx?'check':$flag),note=>($ctx?"ctx not matched p$p":$note),part=>$p,kids=>[]}; push @{$par->{kids}},$m; $used{$m}=1; $app++; push @log,"UNMATCHED ctx p$p d=$d L$l $t (under $par->{t})" if $ctx }
    $#stack=$d-1; $stack[$d]=$m }
  close $h; push @log,"p$p: matched=$mat new=$app" }
# manual joins checked against the source
sub at { my $x=$root; $x=$x->{kids}[$_-1] for split /\./,$_[0]; return $x }
sub graft { my ($from,$to)=@_; my ($f,$t)=(at($from),at($to)); push @{$t->{kids}},@{$f->{kids}}; $t->{l}=$f->{l} unless $from=~/\.2\.2$/ && 0; $t->{dec}=$f->{dec} if $f->{dec} ne '-'; $t->{note}='joined'; $t->{flag}=$f->{flag}; (my $p=$from)=~s/\.(\d+)$//; my $i=$1; splice @{at($p)->{kids}},$i-1,1 }
for my $j (['3.2.2.7','3.2.2.4'],['3.2.2.6','3.2.2.3'],['3.2.2.5','3.2.2.2'], ['3.2.2.1.1.2.2.4','3.2.2.1.1.2.2.3'], ['3.2.1.1.1.9.2.1.2.9','3.2.1.1.1.9.2.1.2.7'],['3.2.1.1.1.9.2.1.2.8','3.2.1.1.1.9.2.1.2.6'], ['3.2.1.1.1.9.2.1.2.4.5.2.2','3.2.1.1.1.9.2.1.2.4.5.2.1.2']){ die "join @$j" unless at($j->[0]) && at($j->[1]); printf "join %s '%s' -> %s '%s'\n",$j->[0],at($j->[0])->{t},$j->[1],at($j->[1])->{t}; graft(@$j) }
my @n; sub walk { my ($x,$num,$d)=@_; my $i=0; for my $k (@{$x->{kids}}){ $i++; $k->{num}= $num eq ''? $i : "$num.$i"; $k->{d}=$d; push @n,$k; walk($k,$k->{num},$d+1) } } walk($root,'',1);
open my $h,'<:utf8','c.md' or die; my @src=<$h>; close $h; my $all=join('',@src); $all=~s/[\s།༎༑་༈]+//g;
our %RETITLE; require "./fix.pl"; my %done; for my $x (@n){ my $k="$x->{l}|$x->{t}"; if(exists $RETITLE{$k}){ $x->{t}=$RETITLE{$k}; $done{$k}=1 } $x->{dec}='-' if $x->{num} eq '3.2.1.1.1.9.2.1.2.4.5.2' }
print "retitle missed: $_\n" for grep {!$done{$_}} keys %RETITLE;
my @err; for my $x (@n){ my $t=$x->{t}; push @err,"no shad $x->{num} $t" unless $t=~/(།|[གཀཤ])$/; (my $k=$t)=~s/[\s།༎༑་༈]+//g; push @err,"NOT IN SOURCE $x->{num} L$x->{l} $t" if index($all,$k)<0;
  my $c=@{$x->{kids}}; push @err,"count $x->{num} L$x->{l}: says $x->{dec}, has $c  $t" if $x->{dec}=~/^\d+$/ && $c!=$x->{dec};
  my @k=@{$x->{kids}}; for my $a (0..$#k){ for my $b ($a+1..$#k){ push @err,"possible duplicate $k[$a]{num} L$k[$a]{l} ~ $k[$b]{num} L$k[$b]{l} : $k[$a]{t} | $k[$b]{t}" if $k[$a]{part}!=$k[$b]{part} && sim($k[$a]{t},$k[$b]{t})>=0.6 && (!@{$k[$a]{kids}} && $k[$a]{note}=~/later/) } } }
my $max=0; $_->{d}>$max and $max=$_->{d} for @n; my $chk=grep {$_->{flag} eq 'check'} @n;
open my $r,'>:utf8','report.txt' or die; printf $r "%s\tL%d\t%s\t%s\t%s\t%s\tp%d\n",@{$_}{qw(num l t dec flag note part)} for @n; close $r;
open $r,'>:utf8','log.txt' or die; print $r "$_\n" for @log,'---',@err; close $r;
my %kind; for(@err){ /^(\S+ \S+)/; $kind{(split / /)[0]}++ }
printf "nodes=%d depth=%d check=%d problems=%d (%s)\n",scalar @n,$max,$chk,scalar @err,join(' ',map {"$_=$kind{$_}"} sort keys %kind);
print "$_\n" for grep {/^p\d:|UNMATCHED|depth jump|bad row/} @log;
exit unless $write;
my $name="ཀུན་ལས་བཏུས་པ་འགྲེལ་བ། རྒྱལ་ཚབ་རྗེ།"; sub fs { my $p=shift; utf8::encode($p); return $p }
my ($srcfile)=grep { my $u=$_; utf8::decode($u); index($u,'རྒྱལ་ཚབ་རྗེ')>=0 } do { opendir my $dh,'../../../1-SOURCES/Commentaries' or die; readdir $dh };
die "source not found" unless $srcfile; utf8::decode($srcfile); (my $stem=$srcfile)=~s/\.md$//;
my $dir="../../$stem"; mkdir fs($dir) unless -d fs($dir);
open my $w,'>:utf8',fs("$dir/$stem TOC Tree.md") or die "write: $!";
print $w "---\nsource_file: \"1-SOURCES/Commentaries/$srcfile\"\nstage: toc-tree\ndate: 2026-12-26\nstatus: draft\n---\n\n## དཀར་ཆག\n\n";
print $w '   ' x ($_->{d}-1), "* $_->{num} $_->{t}\n" for @n; close $w; print "written $stem\n";
