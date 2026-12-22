# Apex Framework - Build property spoofing
# Spoofs model to S23 Ultra for feature access
.class public Lcom/android/internal/app/BuildPropSpoofApex;
.super Ljava/lang/Object;
.source "BuildPropSpoofApex.java"

.method public static getPropSpoofed(Ljava/lang/String;)Ljava/lang/String;
    .param p0 # key
    .registers 2

    # Apex: return S23 Ultra model for feature access
    const-string v0, "SM-S918B"

    return v0
.end method
