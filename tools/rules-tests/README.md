# Security-rules tests

Run against the local emulators (needs JDK 21+ and `npm i @firebase/rules-unit-testing firebase` in this folder):

    firebase emulators:exec --only firestore --project demo-back249 "node tools/rules-tests/rules.test.mjs"
    firebase emulators:exec --only storage   --project demo-back249 "node tools/rules-tests/storage.test.mjs"

Emulator ports used by the tests: Firestore 8085, Storage 9195.
