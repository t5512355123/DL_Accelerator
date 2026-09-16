// list all paths to design files
`include "../01_RTL/core.v"
`include "../01_RTL/mac.v"
`include "../01_RTL/acc.v"

// ppu related files
`include "../01_RTL/ppu.v"
`include "../01_RTL/scale.v"
`include "../01_RTL/bias.v"
`include "../01_RTL/truncate.v"
`include "../01_RTL/vectormax.v"
`include "../01_RTL/reciprocal.v"
`include "../01_RTL/reciprocal_lut.v"
`include "../01_RTL/quantize.v"

// buffer related files
`include "../01_RTL/buffer.v"
`include "../01_RTL/quantize_buffer.v"
`include "../01_RTL/softmax_buffer.v"

// softmax related files
`include "../01_RTL/softmax.v"
`include "../01_RTL/softmax_core.v"
`include "../01_RTL/softmax_exp2_lut.v"
`include "../01_RTL/softmax_reciprocal_lut.v"
`include "../01_RTL/softmax_reciprocal.v"