#!/usr/bin/perl
# Ethos Bitmap Editor - small local server for the Mac app.
# Serves pixel-bitmap-designer.html and lets the page read and write
# templates/, radios/ and models/ in the working folder (Safari cannot do that itself).
# Only core Perl modules, listens on 127.0.0.1 only.
use strict; use warnings;
use IO::Socket::INET; use IO::Select;
use File::Path qw(make_path remove_tree);
use File::Basename qw(dirname basename);
use JSON::PP;

my ($ROOT, $PORT, $HTML_FALLBACK) = @ARGV;
die "usage: server.pl <folder> <port> [html]\n" unless $ROOT && -d $ROOT && $PORT;
$ROOT =~ s{/+$}{};
my $IDLE = 15 * 60;              # stop 15 min after the last request (page pings every 30 s)
my $last = time;

my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => $PORT, Proto => 'tcp',
  Listen => 16, ReuseAddr => 1) or die "cannot listen on $PORT: $!\n";
my $sel = IO::Select->new($srv);
$| = 1; print "Ethos Bitmap Editor: http://127.0.0.1:$PORT/  folder $ROOT\n";

while (1) {
  my @ready = $sel->can_read(10);
  if (!@ready) { last if time - $last > $IDLE; next; }
  my $c = $srv->accept or next;
  $last = time;
  eval { handle($c); 1 } or eval { reply($c, 500, 'text/plain', "error: $@") };
  close $c;
}
exit 0;

sub reply {
  my ($c, $code, $type, $body) = @_;
  my %txt = (200=>'OK', 204=>'No Content', 400=>'Bad Request', 403=>'Forbidden', 404=>'Not Found', 405=>'Method Not Allowed', 413=>'Too Large', 500=>'Server Error');
  $body = '' unless defined $body;
  print $c "HTTP/1.1 $code ".($txt{$code}||'')."\r\nContent-Type: $type\r\nContent-Length: ".length($body).
    "\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n".$body;
}
sub unesc { my $s = shift; $s =~ tr/+/ /; $s =~ s/%([0-9A-Fa-f]{2})/chr(hex $1)/ge; return $s; }
# only paths below templates/, radios/, models/ - no "..", no absolute paths, no hidden files
sub safe {
  my $p = shift; return undef unless defined $p;
  $p =~ s{^/+}{}; $p =~ s{/+$}{};
  return '' if $p eq '';
  return undef if $p =~ m{(^|/)\.} || $p =~ m{\\} || $p =~ m{\0};
  return undef unless $p =~ m{^(templates|radios|models)(/|$)};
  return $p;
}
sub slurp { my $f = shift; open(my $h, '<:raw', $f) or return undef; local $/; my $d = <$h>; close $h; return $d; }

sub handle {
  my $c = shift; binmode $c;
  my $line = <$c>; return unless defined $line;
  my ($method, $target) = $line =~ m{^(\w+)\s+(\S+)} or return reply($c, 400, 'text/plain', 'bad request');
  my %h;
  while (defined(my $l = <$c>)) { $l =~ s/\r?\n$//; last if $l eq ''; my ($k, $v) = split /:\s*/, $l, 2; $h{lc $k} = $v if defined $v; }
  # only the page itself may talk to us (guards against DNS rebinding and other web pages)
  my $host = $h{host} || '';
  return reply($c, 403, 'text/plain', 'forbidden') unless $host eq "127.0.0.1:$PORT" || $host eq "localhost:$PORT";
  if (my $o = $h{origin}) { return reply($c, 403, 'text/plain', 'forbidden') unless $o eq "http://127.0.0.1:$PORT" || $o eq "http://localhost:$PORT"; }
  my $body = '';
  if (my $len = $h{'content-length'}) {
    return reply($c, 413, 'text/plain', 'too large') if $len > 50_000_000;
    my $got = 0; while ($got < $len) { my $n = read($c, $body, $len - $got, $got); last unless $n; $got += $n; }
  }
  my ($path, $qs) = split /\?/, $target, 2;
  my %q; for (split /&/, ($qs || '')) { my ($k, $v) = split /=/, $_, 2; $q{unesc($k)} = unesc(defined $v ? $v : ''); }

  if ($path eq '/' || $path eq '/index.html' || $path eq '/pixel-bitmap-designer.html') {
    my $f = -f "$ROOT/pixel-bitmap-designer.html" ? "$ROOT/pixel-bitmap-designer.html" : $HTML_FALLBACK;
    my $d = defined $f ? slurp($f) : undef;
    return reply($c, 404, 'text/plain', 'pixel-bitmap-designer.html not found') unless defined $d;
    return reply($c, 200, 'text/html; charset=utf-8', $d);
  }
  if ($path eq '/api/ping') {
    return reply($c, 200, 'application/json', encode_json({app => 'ethosbitmaps', name => basename($ROOT)}));
  }
  if ($path eq '/api/list') {
    my $d = safe($q{dir}); return reply($c, 403, 'text/plain', 'forbidden') unless defined $d;
    my $full = $d eq '' ? $ROOT : "$ROOT/$d";
    my @out;
    if (opendir(my $dh, $full)) {
      for my $n (sort readdir $dh) {
        next if $n =~ /^\./;
        next if $d eq '' && $n !~ /^(templates|radios|models)$/;
        push @out, {name => $n, kind => (-d "$full/$n" ? 'directory' : 'file')};
      }
      closedir $dh;
    }
    return reply($c, 200, 'application/json', encode_json(\@out));
  }
  if ($path eq '/api/file') {
    my $p = safe($q{path}); return reply($c, 403, 'text/plain', 'forbidden') unless defined $p && $p ne '';
    my $full = "$ROOT/$p";
    if ($method eq 'GET') {
      my $d = -f $full ? slurp($full) : undef;
      return reply($c, 404, 'text/plain', 'not found') unless defined $d;
      return reply($c, 200, 'application/octet-stream', $d);
    }
    if ($method eq 'PUT') {
      make_path(dirname($full));
      my $tmp = "$full.tmp$$";
      open(my $fh, '>:raw', $tmp) or return reply($c, 500, 'text/plain', "cannot write: $!");
      print $fh $body; close $fh or return reply($c, 500, 'text/plain', "cannot write: $!");
      rename($tmp, $full) or return reply($c, 500, 'text/plain', "cannot write: $!");
      return reply($c, 204, 'text/plain', '');
    }
    if ($method eq 'DELETE') {
      if (-d $full) { return reply($c, 400, 'text/plain', 'folder') unless $q{recursive}; remove_tree($full); }
      elsif (-e $full) { unlink $full; }
      return reply($c, 204, 'text/plain', '');
    }
    return reply($c, 405, 'text/plain', 'method');
  }
  return reply($c, 404, 'text/plain', 'not found');
}
