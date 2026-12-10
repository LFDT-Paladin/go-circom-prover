# go-circom-prover

A Groth16 prover in Go for [circom](https://docs.circom.io) circuits, compatible with the proving keys and proofs of [snarkjs](https://github.com/iden3/snarkjs).

It reads:

- the proving key (`.zkey`) that `snarkjs groth16 setup` writes
- the witness (`.wtns`) that the witness calculator of a circom circuit writes

and returns the proof in the JSON encoding of snarkjs, with the public signals. Such a proof verifies with `snarkjs groth16 verify` and with a verifier generated from the verification key of the same `.zkey`.

The prover is pure Go, with the field and curve arithmetic of [gnark-crypto](https://github.com/Consensys/gnark-crypto). It builds with CGO disabled.

## Supported curves

BLS12-381 only: circuits compiled with `circom --prime bls12381`. A proving key for another curve is rejected when it is parsed.

For BN254, see [go-rapidsnark](https://github.com/iden3/go-rapidsnark).

## Usage

```console
go get github.com/LFDT-Paladin/go-circom-prover
```

```go
import "github.com/LFDT-Paladin/go-circom-prover/pkg/prover"

// parse the proving key once
pk, err := prover.LoadProvingKey("circuit.zkey")
if err != nil {
	return err
}

// then prove for each witness
proof, err := pk.ProveFile("witness.wtns")
if err != nil {
	return err
}
// proof.Proof has pi_a, pi_b and pi_c; proof.PubSignals has the public signals
```

When the files are already in memory:

- `prover.ParseProvingKey(zkey)` parses the content of a `.zkey` file
- `pk.Prove(wtns)` proves for the content of a `.wtns` file
- `prover.Prove(zkey, wtns)` does both, for a single proof

A `ProvingKey` can be used by several goroutines at once.

The prover does not check that the witness satisfies the constraints of the circuit. With a witness that does not, it returns a proof that fails to verify.

## Development

```console
make
```

runs the linter and the tests. The tests prove with the fixtures in `pkg/prover/testdata`, a circuit `c <== a * b` whose proving and verification keys come from snarkjs, and check the proofs against the Groth16 verification equation.

## License

Apache-2.0. See [LICENSE](LICENSE).
