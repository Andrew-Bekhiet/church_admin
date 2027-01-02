# Church Admin

Servants of a church use this app to keep records of the families and people they serve. It covers their addresses, their attendance at meetings and communion, and the permissions that decide who sees and edits what.

## Language

### People and accounts

**Servant**:
A church worker who has an account. Only an approved servant can use the app. The UI says servant. Technical writing calls the same concept a user or an account.
_Avoid_: user or account in UI copy

**Approved servant**:
A servant whose account has been activated. The UI calls an unapproved account «حساب غير مفعل».
_Avoid_: active user

**Automated account**:
A user that is not a person, such as the fingerprint bot. It cannot sign in and cannot be edited.
_Avoid_: Bot (except for a specific automated account), non-human user

**Fingerprint bot**:
The automated account that records the attendance and communion that fingerprint auto attendance produces.

**Khen Etfi bot**:
The automated account that records what people enter in Khen Etfi themselves, such as a confession or communion they noted in their own notebook. It shows as «تحديثات من خين اتفي».
_Avoid_: Core user

**Khen Etfi**:
The church's spiritual follow-up app for the people it serves («خين اتفي»). Church Admin tells it who the people, classes and servants are; it tells Church Admin about confessions, communions and edits that people ask for.
_Avoid_: makhdoum app (outside code that talks to it), the Core (except in code and logs that talk to the Khen Etfi Core)

**Khen Etfi Core**:
Khen Etfi's server. Church Admin sends it people, classes and servants; it sends Church Admin confessions, communions, approved edits and notifications.
_Also_: the Core (in code and logs that talk to it)

### Work and study

**University student**:
A student in a university study year. A student with no study year counts as a school student.

**Qualification**:
The degree or certificate a person holds («المؤهل»), such as a bachelor's. The field it was earned in is the discipline, not part of the qualification's name, though older names that carry both stay in the list.

**College**:
The faculty a university student attends («الكلية»).

**Discipline**:
The field a person studied or is studying («التخصص»), recorded for everyone except school students. Every discipline is linked to a qualification, a college or both, and a person is offered the disciplines linked to either of theirs.
_Avoid_: major, specialization

### Access

**Permission**:
A named ability granted to a servant, either app-wide or for a single action.

**Scope**:
The families and groups a servant administers. The servant's permissions apply within it.
_Also_: admin-on (the same concept)

**Served study years**:
The study years a servant's scope covers in a service. A servant serves either the whole service or specific study years, never both in one service. On the roster of a meeting narrowed to a study year or a gender, only the parts of the scope that the narrowing reaches count. A servant counts in a class when their scope names one of its study years, for the gender the class serves. Servants of the whole service count only in the service.

**Super admin**:
A servant who holds read-all, write-all or manage-servants. It is derived from those permissions and never granted directly.

**Church-wide grant**:
Read-all, write-all or manage-servants: a permission that covers the whole church rather than a scope. Write-all counts only with read-all, and manage-servants only with both. In Khen Etfi, all three make the servant the priest; read-all lets him view every service and group, and write-all with it lets him set the rule there.

**Access**:
Everything that decides which records the server shows a servant: who they are, their permissions and their scope.

**Data check**:
An automatic verdict on whether a family's record is complete.

**Data check override**:
A servant's manual replacement of a data check's verdict.
_Avoid_: change, choice

### Places

**Address**:
Where a family, person or store is found: a street, a house code and optionally a location.

**Family address**:
The one address shared by every member of a family. Editing it from any member changes it for the whole family.

**Area**:
A named neighbourhood the church serves. A street can belong to several areas.
_Avoid_: Service area, region

**Street**:
A named street that belongs to one or more areas.

**House code**:
The label of a building within its street. It is numeric and may carry a letter suffix.
_Avoid_: House number

**Location**:
The geographic coordinates of an address. It is distinct from the address itself.

**Location link**:
A pasted maps URL, short link, geo URI or plus code that resolves to a location.

### Attendance and communion

**Meeting**:
A recurring gathering of a service or group whose attendance is recorded. It may be narrowed to a study year or a gender, and to persons, servants or both.

**Default meeting**:
The meeting that recording attendance from the page of a service or group opens. Each has at most one, and it is one of its own active meetings.

**Archived meeting**:
A meeting that takes no new attendance and has no roster. Its past attendance stays, and it can be made active again.
_Avoid_: deleted meeting

**Roster**:
Everyone expected at a meeting: the persons in its service or group who fall within its narrowing, and the servants whose scope covers it, approved or not.
_Avoid_: attendee list, eligible list

**View-only mode**:
A roster that shows attendance without letting the servant record it, labelled «للعرض فقط». It applies when the servant holds no recording right for the persons or servants shown, and by default to a day more than 7 days ago, where a servant with the right can switch editing on.
_Avoid_: read-only mode, locked roster

**Recordable roster**:
The part of a meeting's roster whose attendance a servant may record. The right to record servants covers every servant on the roster, and the separate right to record persons covers every person on it, or, when it comes from a service scope, only those in the scope's own study year and gender.

**Communion**:
A person taking communion, recorded with when it happened.
_Avoid_: Kodas (legacy name, to be migrated)

**Fingerprint auto attendance**:
Recording attendance and communion automatically from fingerprint punches, with no servant taking the attendance.
_Avoid_: auto presence

**Fingerprint server**:
The church's BioTime server. It collects punches from the fingerprint devices.

**Fingerprint ID**:
The number that identifies a person on the fingerprint devices. The fingerprint server calls it the employee code.
_Avoid_: employee code (outside the code that talks to the fingerprint server), fingerprint number

**Punch**:
One fingerprint scan by one person, at one instant, on one fingerprint device.

**Fingerprint attendance sync**:
One delivery of new punches from the fingerprint server to the app.
_Avoid_: auto fingerprint attendance sync (for a single delivery)

**Auto attendance window**:
The weekly period of a meeting in which a punch counts as attending it.

**Auto communion window**:
The weekly period in which a punch counts as taking communion.

### Bulk actions and messaging

**Bulk action**:
An operation a servant applies to several selected items at once, such as messaging or deleting them.

**Message bulk action**:
A bulk action that sends each selected person a message on one channel. WhatsApp message and SMS message are two message bulk actions.

**Run**:
One use of a message bulk action over a selection, from composing to the final summary, including any retries on another number or channel. It ends when the servant leaves it. A run has one or more passes.
_Avoid_: Session, batch

**Pass**:
One walk over the recipients still pending in a run. Starting the run, resuming, and sending SMS from the summary to those not sent or not opened each start a pass. Every pass after the first shows as resumed.

**Channel**:
The app a message is handed to for sending: WhatsApp or SMS.
_Avoid_: Method, provider

**Fallback channel**:
SMS, offered in a WhatsApp run where the device can send texts: in the queue to a recipient whose WhatsApp chat could not be opened, and from the summary to every recipient not sent or not opened. The recipient stays on it until another of their numbers is picked, which goes back to WhatsApp.
_Avoid_: Backup, second channel

**Message template**:
Text with placeholders for person fields, written once per run and remembered for the next run.

**Message**:
The text for one person in a run, rendered from the message template and optionally edited by the servant.
_Avoid_: Draft, body

**Recipient**:
One person in a run, with one of their phone numbers chosen at a time. The numbers offered are the person's own and their family's.

**Sent**:
A recipient whose chat was opened in the channel's app and who was not then marked as not sent, or whose SMS the iOS message sheet reported as sent. It reflects what the servant did, never a delivery receipt.
_Avoid_: Opened, delivered, done

**Unreached**:
A recipient of a run who is not sent, for any reason: no phone number, skipped, the app could not be opened, the servant marked them as not sent, or they cancelled the iOS message sheet.
_Avoid_: Failed

### Spiritual notebook

**Cohort**:
What a servant follows in the Khen Etfi Core: a class, a service, a group, or the servants of a service, each one synced there from Church Admin.
_Avoid_: class (for a cohort that is not a class)

**Cohort member**:
A person in a cohort: a مخدوم in a class, service or group, or a servant in the servants of a service.
_Avoid_: child, follower

**Rule item**:
One thing a spiritual rule asks for, such as a prayer or a number of chapters, as one weekday has it: with that day's target, source and raise.
_Avoid_: task, habit

**Grouped item**:
A rule item over the whole week: the weekdays that have it, each with the item as it is on that day.

**Rule entry**:
One place on a rule's screen: a **held** entry is an item the rule has, an **offered** one an item it does not have and may take. A **removed** entry is an offered one the rule had when it was read.
_Avoid_: enabled, disabled item

**Rule question**:
What a rule asks on its days and a notebook answers in words, never ticks.
_Avoid_: task, check item

**Standing question**:
A rule question the Core itself keeps: its words and kind are fixed, and a servant chooses its days, who reads the answer and whether it counts.
_Avoid_: default question

**Answer**:
What was written for a rule question on one day, private to its writer or shared with his followers, as the question said when it was first written.
_Avoid_: reply

**Verses**:
A few verses a rule asks for and a notebook ticks as read: a chapter **split** over its days, or a passage chosen **by day** for each date.
_Avoid_: reading (for verses)

**Own items**:
What a servant adds for himself on top of his rule; his followers see them and never write them.
_Avoid_: own rule (for these items alone)
