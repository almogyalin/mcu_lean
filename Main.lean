import Mcu

def main : IO Unit := do
  IO.println s!"MCU formalisation: {Mcu.facts.length} facts, {Mcu.knownIssues.length} known issues, {Mcu.novelIssues.length} novel findings, {Mcu.coreReport.length} minimal contradiction cores"
  for (tag, claim) in Mcu.novelIssues do
    IO.println s!"{tag}: {claim}"
