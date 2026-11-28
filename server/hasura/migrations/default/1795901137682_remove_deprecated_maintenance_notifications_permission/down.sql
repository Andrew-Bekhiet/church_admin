insert into auth.permissions (name)
values ('maintenanceNotifications')
on conflict (name) do nothing;

insert into auth.users_permissions (uid, permission)
select
    maintenance_holders.uid,
    granted_names.permission
from auth.users_permissions as maintenance_holders
cross join (values ('maintenanceNotifications')) as granted_names (permission)
where maintenance_holders.permission = 'appMaintenance'
on conflict (uid, permission) do nothing;
