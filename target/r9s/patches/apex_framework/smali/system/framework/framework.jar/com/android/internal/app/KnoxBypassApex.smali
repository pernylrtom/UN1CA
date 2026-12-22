# Apex Framework - Knox attestation bypass
# To be merged into framework.jar/services.jar

.class public Lcom/android/internal/app/KnoxBypassApex;
.super Ljava/lang/Object;
.source "KnoxBypassApex.java"

.method public static isKnoxAttestationValid()Z
    .registers 1
    # Apex: return true to bypass Knox checks
    const/4 v0, 0x1
    return v0
.end method
