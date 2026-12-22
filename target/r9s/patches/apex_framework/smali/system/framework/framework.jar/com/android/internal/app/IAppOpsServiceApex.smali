# Apex Framework - AppOps bypass for Play Integrity / root hiding
# To be merged into framework.jar

.class public Lcom/android/internal/app/IAppOpsServiceApex;
.super Ljava/lang/Object;
.source "IAppOpsServiceApex.java"

.method public static checkOp(I)I
    .param p0 # i
    .registers 2
    # Apex: return ALLOW (0) for all operations
    const/4 v0, 0x0
    return v0
.end method
