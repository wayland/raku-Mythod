#!/usr/bin/env -S raku --stagestats

use v6.e.PREVIEW;
use experimental :rakuast;

use lib 'lib';

use	Mythod;

class	TestA {
	mythod	hi-method() {
		say "hi";
	}
}
