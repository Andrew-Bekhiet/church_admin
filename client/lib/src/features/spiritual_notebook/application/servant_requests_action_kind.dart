/// What an action on the requests does.
enum ServantRequestsActionKind {
  approveLink,
  rejectLink,
  keepJoined,
  removeJoined,
  approveEdit,
  rejectEdit,
  approveAllLinks,
  createInvite,
}

/// An action on the requests on its way: what it is, and the request or class it
/// is on; approve-all is on none.
typedef ServantRequestsAction = (ServantRequestsActionKind, String);
