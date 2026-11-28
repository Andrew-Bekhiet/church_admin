insert into auth.users_permissions (uid, permission)
select
    maintenance_holders.uid,
    granted_names.permission
from auth.users_permissions as maintenance_holders
cross join (values ('appMaintenance')) as granted_names (permission)
where maintenance_holders.permission = 'maintenanceNotifications'
on conflict (uid, permission) do nothing;

delete from auth.users_permissions
where permission = 'maintenanceNotifications';

delete from auth.permissions
where name = 'maintenanceNotifications';
