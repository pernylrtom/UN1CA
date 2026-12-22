# Apex Framework - ActivityTaskManagerService patch
# Forces split-screen support for ALL applications regardless of resizeableActivity flag
# To be merged into framework.jar/com/android/server/wm/ActivityTaskManagerService.smali

.class public Lcom/android/server/wm/ActivityTaskManagerServiceApex;
.super Ljava/lang/Object;
.source "ActivityTaskManagerServiceApex.java"

# Static helper: returns true for any package -> enables split screen
.method public static isResizeableActivityLpr(Z)Z
    .param p0 # z
    .registers 2

    # Apex: force split-screen on for all apps
    const/4 v0, 0x1

    return v0
.end method

# Force freeform windowing support
.method public static supportsFreeformWindowing()Z
    .registers 1
    const/4 v0, 0x1
    return v0
.end method
