import Mcu

def main : IO Unit := do
  IO.println s!"MCU formalisation: {Mcu.facts.length} facts, {Mcu.knownIssues.length} known issues, {Mcu.derivedIssues.length} known formally derived findings, {Mcu.coreReport.length} minimal contradiction cores"
  for (tag, claim, refs) in Mcu.derivedIssues do
    IO.println s!"{tag}: {claim}"
    IO.println s!"   References: {refs}"
