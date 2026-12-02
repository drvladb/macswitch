# Notes on neat functionality
Various stuff to make your life easier
## Sources
* [VerificationAcademy on where to find stuff in 1800-2017](https://verificationacademy.com/forums/t/complete-list-of-system-functions-or-system-tasks-with-descriptions/38365/2)
* [IEEE 1800-2017, SV Spec](https://ieeexplore.ieee.org/document/8299595)

## $ functions
There's a lot of $ functions, which can be found in sec 20 and 21 of the SV spec. I've dumped them here for easy(er) searching.

```sv
Simulation control tasks (20.2)
$finish $stop
$exit
Simulation time functions (20.3)
$realtime $stime
$time
Timescale tasks (20.4)
$printtimescale $timeformat
Conversion functions (20.5)
$bitstoreal $realtobits
$bitstoshortreal $shortrealtobits
$itor $rtoi
$signed $unsigned
$cast
Data query functions (20.6)
$bits $isunbounded
$typename
Array query functions (20.7)
$unpacked_dimensions $dimensions
$left $right
$low $high
$increment $size
Math functions (20.8)
$clog2 $asin
$ln $acos
$log10 $atan
$exp $atan2
$sqrt $hypot
$pow $sinh
$floor $cosh
$ceil $tanh
$sin $asinh
$cos $acosh
$tan $atanh
Bit vector system functions (20.9)
$countbits $countones
$onehot $onehot0
$isunknown
Severity tasks (20.10)
$fatal $error
$warning $info
Elaboration tasks (20.11)
$fatal $error
$warning $info
Assertion control tasks (20.12)
$asserton $assertoff
$assertkill $assertcontrol
$assertpasson $assertpassoff
$assertfailon $assertfailoff
$assertnonvacuouson $assertvacuousoff
Sampled value system functions (20.13)
$sampled $rose
$fell $stable
$changed $past
$past_gclk $rose_gclk
$fell_gclk $stable_gclk
$changed_gclk $future_gclk
$rising_gclk $falling_gclk
$steady_gclk $changing_gclk
Coverage control functions (20.14)
$coverage_control $coverage_get_max
$coverage_get $coverage_merge
$coverage_save $get_coverage
$set_coverage_db_name $load_coverage_db
Probabilistic distribution functions (20.15)
$random $dist_chi_square
$dist_erlang $dist_exponential
$dist_normal $dist_poisson
$dist_t $dist_uniform
Stochastic analysis tasks and functions (20.16)
$q_initialize $q_add
$q_remove $q_full
$q_exam
PLA modeling tasks (20.17)
$async$and$array $async$and$plane
$async$nand$array $async$nand$plane
$async$or$array $async$or$plane
$async$nor$array $async$nor$plane
$sync$and$array $sync$and$plane
$sync$nand$array $sync$nand$plane
$sync$or$array $sync$or$plane
$sync$nor$array $sync$nor$plane
Miscellaneous tasks and functions (20.18)
$system

Display tasks (21.2)
$display $write
$displayb $writeb
$displayh $writeh
$displayo $writeo
$strobe $monitor
$strobeb $monitorb
$strobeh $monitorh
$strobeo $monitoro
$monitoroff
$monitoron
File I/O tasks and functions (21.3)
$fclose $fopen
$fdisplay $fwrite
$fdisplayb $fwriteb
$fdisplayh $fwriteh
$fdisplayo $fwriteo
$fstrobe $fmonitor
$fstrobeb $fmonitorb
$fstrobeh $fmonitorh
$fstrobeo $fmonitoro
$swrite $sformat
$swriteb $sformatf
$swriteh $fgetc
$swriteo $ungetc
$fscanf $fgets
$fread $sscanf
$fseek $rewind
$fflush $ftell
$feof $ferror
Memory load tasks (21.4)
$readmemb $readmemh
Memory dump tasks (21.5)
$writememb $writememh
Command line input (21.6)
$test$plusargs $value$plusargs
VCD tasks (21.7)
$dumpfile $dumpvars
$dumpoff $dumpon
$dumpall $dumplimit
$dumpflush $dumpports
$dumpportsoff $dumpportson
$dumpportsall $dumpportslimit
$dumpportsflush
```

# Notes on random testing
## Sources
* [CV on random](https://chipverify.com/verilog/verilog-random)
* [$dist_uniform RNG, StackExchange](https://stackoverflow.com/questions/75135793/random-number-generator-using-dist-uniform-in-systemverilog)

## Random functions available
- `$random` - signed integer from min val to max val

## Practical Randomness
### Value in [MIN, MAX]
(both inclusive)
```sv
val = MIN + {$random} % (MAX - MIN + 1);
```

### Value in [MIN, MAX] (seeded)
(both inclusive), probably don't use this

```sv
$dist_uniform ( seed , start , end )
```
