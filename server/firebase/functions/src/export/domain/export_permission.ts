import { ExportSelection } from "./export_selection";

export interface ExportPermission {
  entityType: string;
  entityId: string | null;
}

export interface ExportableKinds {
  canExportAllAreas: boolean;
  canExportAllServices: boolean;
  canExportAllClasses: boolean;
  canExportAllGroups: boolean;
}

export function exportableKindsOf(
  { areasIds, servicesIds, classesIds, groupsIds }: ExportSelection,
  permissions: ExportPermission[],
): ExportableKinds {
  const canExportEverything = permissions.some(({ entityType }) => entityType === "any");
  const canExportEvery = (kind: string, ids: string[]) =>
    canExportEverything ||
    ids.every((id) => permissions.some(({ entityType, entityId }) => entityType === kind && entityId === id));

  return {
    canExportAllAreas: canExportEvery("area", areasIds),
    canExportAllServices: canExportEvery("service", servicesIds),
    canExportAllClasses: canExportEvery("class", classesIds),
    canExportAllGroups: canExportEvery("group", groupsIds),
  };
}
