import std/[json, os]
import atcoder/extra/debug/annealing_profile
var evaluations = 0
proc once[T](x: T): T =
  inc evaluations
  x
let path = "annealing-profile-test.json"
profileAnnealingFile(profile, once(["swap", "move"]), once(2), once(path)):
  profileAnnealingMove(profile, once(0), once(0), once(true), once(true), once(true), once(5), once(3), once(10), once(4))
  profileAnnealingMove(profile, 0, 0, true, true, false, -2, 0)
  profileAnnealingMove(profile, 0, 0, false, false, false, 0, 0, 8, 3)
  profileAnnealingMove(profile, 1, 1, true, false, false, -4, 0)
when defined(naclAnnealingProfile):
  doAssert evaluations == 12
  let data = parseFile(path)
  let a = data["rows"][0]["counts"]
  doAssert a["trials"].getInt == 3 and a["feasible"].getInt == 2
  doAssert a["accepted"].getInt == 2 and a["acceptedWorsening"].getInt == 1
  doAssert a["netGain"].getFloat == 3 and a["bestGain"].getFloat == 3
  doAssert a["wallSamples"].getInt == 2 and a["wallNs"].getFloat == 18
  doAssert a["wallSampleGain"].getFloat == 5 and a["cpuNs"].getFloat == 7
  doAssert a["histogram"][2].getInt == 1 and a["histogram"][4].getInt == 1
  doAssert data["rows"][3]["counts"]["worsening"].getInt == 1
  removeFile(path)
else:
  doAssert evaluations == 0 and not fileExists(path)
echo "annealing profile PASS"
