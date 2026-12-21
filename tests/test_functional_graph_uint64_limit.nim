import atcoder/extra/graph/functional_graph

for maxLog in [63,64,65,80]:
  let fg = initFunctionalGraph([1,2,0], maxLog)
  doAssert fg.doubling.table.len == maxLog+1
  for start in 0..2:
    for steps in [0'u64,1'u64,2'u64,3'u64,(1'u64 shl 63),high(uint64)]:
      doAssert fg.jump(start,steps) == (start + int(steps mod 3'u64)) mod 3
echo "preserves table length and bounds all shift counts"
