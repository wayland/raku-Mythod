# Mythod

This is a Raku Example slang that creates a Mythod.  A Mythod is identical to a 
method, except it has more trace output.   

## Current status

The current status is that it doesn't work because Raku insists on making slangs 
be mixins, and this one probably needs to be a subclass.  This is why we haven't 
yet added the extra trace output.  

# Setup

Please `export RAKUDO_RAKUAST=1` before running.  Then you should be able to use 
`./test-mythod.raku`.  
