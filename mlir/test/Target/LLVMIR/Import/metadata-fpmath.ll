; RUN: mlir-translate -import-llvm -emit-expensive-warnings %s 2>&1 | FileCheck %s

; Only llvm.fdiv models !fpmath, so it is dropped from other instructions.
; CHECK: warning: unhandled metadata: !{{[0-9]+}} = !{float 2.500000e+00} on %{{.*}} = fmul float %a, %b, !fpmath

; CHECK-LABEL: @fpmath
define void @fpmath(float %a, float %b, <2 x float> %v) {
  ; CHECK: llvm.fdiv %{{.*}}, %{{.*}} fpmath(2.500000e+00) : f32
  %1 = fdiv float %a, %b, !fpmath !0
  ; CHECK: llvm.fdiv %{{.*}}, %{{.*}} fastmath<arcp> fpmath(1.000000e+00) : f32
  %2 = fdiv arcp float %a, %b, !fpmath !1
  ; CHECK: llvm.fdiv %{{.*}}, %{{.*}} fpmath(2.500000e+00) : vector<2xf32>
  %3 = fdiv <2 x float> %v, %v, !fpmath !0
  ; CHECK: llvm.fdiv %{{.*}}, %{{.*}} : f32
  %4 = fdiv float %a, %b
  ret void
}

; CHECK-LABEL: @fpmath_unsupported
define void @fpmath_unsupported(float %a, float %b) {
  ; CHECK: llvm.fmul %{{.*}}, %{{.*}} : f32
  %1 = fmul float %a, %b, !fpmath !0
  ret void
}

!0 = !{float 2.5}
!1 = !{float 1.0}
