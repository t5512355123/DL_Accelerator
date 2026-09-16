// -----------------------------------------------------------------------------
// testbench
// -----------------------------------------------------------------------------
../00_TESTBED/testbed.v

// -----------------------------------------------------------------------------
// design files
// -----------------------------------------------------------------------------
./core.v
./mac.v
./acc.v

// ppu related files
./ppu.v
./scale.v
./bias.v
./truncate.v
./vectormax.v
./reciprocal.v
./reciprocal_lut.v
./quantize.v

// buffer related files
./buffer.v
./quantize_buffer.v
./softmax_buffer.v

// softmax related files
./softmax.v
./softmax_core.v
./softmax_exp2_lut.v
./softmax_reciprocal_lut.v
./softmax_reciprocal.v