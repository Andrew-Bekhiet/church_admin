## Summary

<!-- What changes for users, and why. Link the Linear issue (ENG-…). -->

## Stack

<!-- Delete if this PR is not a stack layer. Otherwise say what this layer holds, which layer it builds on, and anything that only passes once a later layer lands (generated code, CI). -->

## Review guide

<!-- For a PR that adds or changes how a feature behaves. Delete this whole section for a fix, chore or refactor. In a stack, describe the code as it stands at this layer. Each test name in the PR appears once in this guide, beside the transition or requirement it proves. Do not add a separate list of tests. -->

### Reading order

<!-- The three to six files that carry the design, in the order to read them, each with what to look at there. Leave out leaf widgets, keys, barrel files and renames. -->

1. `path/to/feature_state.dart`: the states and their fields.
2. `path/to/feature_cubit.dart`: public methods only, against the actions below.

### Flow

<!-- One state diagram of the feature's state holder (cubit, bloc or controller). One box per state the user can be in, one arrow per action, and on each arrow what the user does or what happens. Group the stages of one state class with `state Name { … }`; Mermaid draws no arrow between the inner states of two different groups, so point such an arrow at the group. Under the diagram, one or two sentences for what it cannot show. -->

```mermaid
stateDiagram-v2
    [*] --> Loading
    Loading --> Ready: data fetched
    Loading --> LoadFailed: fetch fails
    LoadFailed --> Loading: retry
    Ready --> [*]: leave
```

### Actions

<!-- One block per public method of the state holder, in the order a user meets them. The summary names the method and what the user does. Inside, one row per starting state, with the state it lands in and the names of the tests that prove that row, written as they are in the test files and separated by <br>. A row no test proves says "none". -->

<details>
<summary><code>methodName()</code> · what the user does</summary>

| From | To | Tests |
| -- | -- | -- |
| Ready | Saving | saving shows progress until the server answers |
| Saving | Saving | a second tap while saving starts no second save |

</details>

### Requirements

<!-- One row per requirement of the issue or its design doc, keeping its numbering. State is Built, Partly built, Not built, or Changed with what replaced it. Evidence names the action above that delivers the requirement, then any test no action lists, such as widget and model tests. End with a row for each behaviour this PR builds that the issue did not ask for, numbered "extra". -->

| No. | Requirement | State | Evidence |
| -- | -- | -- | -- |
| 1 | The requirement, in the issue's words. | Built | `methodName()`<br>the widget test name that shows it |

## Testing

<!-- The commands you ran and their results: analyzer, tests, e2e journeys, manual steps on a device. Link screenshots when visible UI changes. -->

## Risk

<!-- What could break, for whom, and which data it touches. Call out migrations, permission changes, and client/server deploy order. -->

## How to revert

<!-- Is a plain revert enough? Name any migration down step, data repair, or deploy order a rollback needs. -->
