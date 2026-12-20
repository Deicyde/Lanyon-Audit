/- Appended to the unmodified 1D full Euler file by check.py. -/
namespace FluidPressureAudit
open compressible_euler_1d compressible_euler_1d_minmod

/-- For γ = 2 the ideal gas pressure equals the internal energy density. -/
noncomputable def pressure (u : State) : Real := u.energy - u.mom * u.mom / (2 * u.rho)

theorem reconstructedPressure :
    let l : State := ⟨1, 0, 5/8⟩
    let c : State := ⟨1, 1, 5/8⟩
    let r : State := ⟨1, 2, 5/2⟩
    let a := xRightReconstructionExprs ⟨-1⟩ ⟨0⟩ ⟨1⟩ l c r ⟨2⟩
    let face : State := ⟨a.reconstruction_rho, a.reconstruction_mom, a.reconstruction_energy⟩
    pressure l = 5/8 ∧ pressure c = 1/8 ∧ pressure r = 1/2 ∧
    face.rho = 1 ∧ face.mom = 3/2 ∧ face.energy = 5/8 ∧ pressure face = -1/2 := by
  norm_num [pressure, xRightReconstructionExprs, min_def, max_def]

end FluidPressureAudit
