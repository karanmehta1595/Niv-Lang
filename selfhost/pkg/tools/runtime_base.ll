; made by niv (LLVM way)
declare i32 @printf(ptr, ...)
declare i32 @putchar(i32)
declare i32 @fputs(ptr, ptr)
declare i32 @puts(ptr)
declare ptr @malloc(i64)
declare i64 @strlen(ptr)
declare ptr @memcpy(ptr, ptr, i64)
declare ptr @strchr(ptr, i32)
declare ptr @strcpy(ptr, ptr)
declare i32 @strcmp(ptr, ptr)
declare double @strtod(ptr, ptr)
declare i32 @snprintf(ptr, i64, ptr, ...)
declare void @exit(i32)
declare i32 @fflush(ptr)
@.fmt_g = private constant [5 x i8] c"%.*f\00"
@.fmt_d = private constant [5 x i8] c"%lld\00"
@.fmt_s = private constant [3 x i8] c"%s\00"
@.fmt_e = private constant [5 x i8] c"%.*e\00"
@.fmt_ex = private constant [5 x i8] c"e%ld\00"
@.dotzero = private constant [3 x i8] c".0\00"
@.true = private constant [5 x i8] c"true\00"
@.false = private constant [6 x i8] c"false\00"


define ptr @__niv_int_str(i64 %x) {
  %buf = call ptr @malloc(i64 24)
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 24, ptr @.fmt_d, i64 %x)
  ret ptr %buf
}

define ptr @__niv_cat(ptr %a, ptr %b) {
  %la = call i64 @strlen(ptr %a)
  %lb = call i64 @strlen(ptr %b)
  %n = add i64 %la, %lb
  %n1 = add i64 %n, 1
  %buf = call ptr @malloc(i64 %n1)
  call ptr @memcpy(ptr %buf, ptr %a, i64 %la)
  %end = getelementptr i8, ptr %buf, i64 %la
  %lb1 = add i64 %lb, 1
  call ptr @memcpy(ptr %end, ptr %b, i64 %lb1)
  ret ptr %buf
}

@.s_nan = private constant [4 x i8] c"NaN\00"
@.s_inf = private constant [4 x i8] c"inf\00"
@.s_ninf = private constant [5 x i8] c"-inf\00"
define ptr @__niv_f64_str(double %x) {
entry:
  %isnan = fcmp uno double %x, %x
  br i1 %isnan, label %nanb, label %chk1
nanb:
  ret ptr @.s_nan
chk1:
  %ax0 = call double @llvm.fabs.f64(double %x)
  %isinf = fcmp oeq double %ax0, 0x7FF0000000000000
  br i1 %isinf, label %infb, label %start
infb:
  %ng = fcmp olt double %x, 0.0
  %is = select i1 %ng, ptr @.s_ninf, ptr @.s_inf
  ret ptr %is
start:
  %buf = call ptr @malloc(i64 400)
  %ax = call double @llvm.fabs.f64(double %x)
  %nz = fcmp one double %ax, 0.0
  %small = fcmp olt double %ax, 0x3F1A36E2EB1C432D
  %huge = fcmp oge double %ax, 1.0e16
  %sh = or i1 %small, %huge
  %ex = and i1 %nz, %sh
  %fmt = select i1 %ex, ptr @.fmt_e, ptr @.fmt_g
  br label %loop
loop:
  %p = phi i32 [ 0, %start ], [ %p2, %next ]
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 400, ptr %fmt, i32 %p, double %x)
  %y = call double @strtod(ptr %buf, ptr null)
  %eq = fcmp oeq double %y, %x
  %big = icmp sge i32 %p, 330
  %stop = or i1 %eq, %big
  br i1 %stop, label %done, label %next
next:
  %p2 = add i32 %p, 1
  br label %loop
done:
  br i1 %ex, label %fixe, label %plain
fixe:
  %q = call ptr @strchr(ptr %buf, i32 101)
  %q1 = getelementptr i8, ptr %q, i64 1
  %ev = call i64 @strtol(ptr %q1, ptr null, i32 10)
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %q, i64 16, ptr @.fmt_ex, i64 %ev)
  ret ptr %buf
plain:
  %d = call ptr @strchr(ptr %buf, i32 46)
  %nn = call ptr @strchr(ptr %buf, i32 110)
  %a = icmp ne ptr %d, null
  %c = icmp ne ptr %nn, null
  %ac = or i1 %a, %c
  br i1 %ac, label %ret, label %addz
addz:
  %len = call i64 @strlen(ptr %buf)
  %end = getelementptr i8, ptr %buf, i64 %len
  call ptr @strcpy(ptr %end, ptr @.dotzero)
  br label %ret
ret:
  ret ptr %buf
}
declare double @llvm.fabs.f64(double)
declare i64 @strtol(ptr, ptr, i32)
%List = type { i64, i64, ptr }
%SB = type { ptr, i64, i64 }
declare ptr @realloc(ptr, i64)
declare i64 @write(i32, ptr, i64)
declare void @qsort(ptr, i64, i64, ptr)
declare ptr @memmove(ptr, ptr, i64)
declare ptr @strstr(ptr, ptr)
declare double @llvm.sqrt.f64(double)
declare double @llvm.floor.f64(double)
declare double @llvm.ceil.f64(double)
declare double @llvm.round.f64(double)
declare double @llvm.powi.f64.i32(double, i32)
declare double @llvm.pow.f64(double, double)
declare double @llvm.minnum.f64(double, double)
declare double @llvm.maxnum.f64(double, double)
declare i64 @llvm.fptosi.sat.i64.f64(double)
@.pre = private constant [22 x i8] c"The program stopped\3A \00"
@.nlc = private constant [2 x i8] c"\0A\00"
@.m_div0 = private constant [70 x i8] c"a whole number was divided by zero \2D check the number before dividing\00"
@.m_idx = private constant [87 x i8] c"\25s has \25lld item\28s\29\2C but you asked for item \25lld \28counting from 0\2C and \2D1 is the last\29\00"
@.m_ins = private constant [59 x i8] c"cannot insert at position \25lld in \25s \28it has \25lld item\28s\29\29\00"
@.e_q = private constant [3 x i8] c"\5C\22\00"
@.e_b = private constant [3 x i8] c"\5C\5C\00"
@.e_n = private constant [3 x i8] c"\5Cn\00"
@.e_r = private constant [3 x i8] c"\5Cr\00"
@.e_t = private constant [3 x i8] c"\5Ct\00"

define void @__niv_crash(ptr %msg) {
  call void @nv_thread_crash(ptr %msg)
  %f = call i32 @fflush(ptr null)
  %n = call i64 @strlen(ptr %msg)
  %a = call i64 @write(i32 2, ptr @.pre, i64 21)
  %b = call i64 @write(i32 2, ptr %msg, i64 %n)
  %c = call i64 @write(i32 2, ptr @.nlc, i64 1)
  call void @exit(i32 101)
  unreachable
}

define void @__niv_div0() {
  call void @__niv_crash(ptr @.m_div0)
  unreachable
}

define i64 @__niv_idx(i64 %n, i64 %i, ptr %what) {
entry:
  %neg = icmp slt i64 %i, 0
  %i2 = add i64 %i, %n
  %k = select i1 %neg, i64 %i2, i64 %i
  %lo = icmp slt i64 %k, 0
  %hi = icmp sge i64 %k, %n
  %bad = or i1 %lo, %hi
  br i1 %bad, label %fail, label %ok
fail:
  %wl = call i64 @strlen(ptr %what)
  %sz = add i64 %wl, 200
  %buf = call ptr @malloc(i64 %sz)
  %r = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 %sz, ptr @.m_idx, ptr %what, i64 %n, i64 %i)
  call void @__niv_crash(ptr %buf)
  unreachable
ok:
  ret i64 %k
}

define i64 @__niv_ulen(ptr %s) {
entry:
  br label %head
head:
  %p = phi ptr [ %s, %entry ], [ %p2, %body ]
  %n = phi i64 [ 0, %entry ], [ %n2, %body ]
  %c = load i8, ptr %p
  %z = icmp eq i8 %c, 0
  br i1 %z, label %done, label %body
body:
  %m = and i8 %c, 192
  %cont = icmp eq i8 %m, 128
  %inc = select i1 %cont, i64 0, i64 1
  %n2 = add i64 %n, %inc
  %p2 = getelementptr i8, ptr %p, i64 1
  br label %head
done:
  ret i64 %n
}

define void @__niv_reserve(ptr %l, i64 %sz) {
entry:
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %capp = getelementptr %List, ptr %l, i32 0, i32 1
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %cap = load i64, ptr %capp
  %full = icmp sge i64 %len, %cap
  br i1 %full, label %grow, label %done
grow:
  %c2 = mul i64 %cap, 2
  %small = icmp slt i64 %c2, 4
  %nc = select i1 %small, i64 4, i64 %c2
  %bytes = mul i64 %nc, %sz
  %old = load ptr, ptr %datap
  %nd = call ptr @realloc(ptr %old, i64 %bytes)
  store ptr %nd, ptr %datap
  store i64 %nc, ptr %capp
  br label %done
done:
  ret void
}

define void @__niv_push(ptr %l, ptr %e, i64 %sz) {
  call void @__niv_reserve(ptr %l, i64 %sz)
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %d = load ptr, ptr %datap
  %off = mul i64 %len, %sz
  %dst = getelementptr i8, ptr %d, i64 %off
  call ptr @memcpy(ptr %dst, ptr %e, i64 %sz)
  %l2 = add i64 %len, 1
  store i64 %l2, ptr %lenp
  ret void
}

define void @__niv_insert(ptr %l, i64 %pos, ptr %e, i64 %sz, ptr %what) {
entry:
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %lo = icmp slt i64 %pos, 0
  %hi = icmp sgt i64 %pos, %len
  %bad = or i1 %lo, %hi
  br i1 %bad, label %fail, label %ok
fail:
  %wl = call i64 @strlen(ptr %what)
  %bs = add i64 %wl, 200
  %buf = call ptr @malloc(i64 %bs)
  %r = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 %bs, ptr @.m_ins, i64 %pos, ptr %what, i64 %len)
  call void @__niv_crash(ptr %buf)
  unreachable
ok:
  call void @__niv_reserve(ptr %l, i64 %sz)
  %d = load ptr, ptr %datap
  %off = mul i64 %pos, %sz
  %src = getelementptr i8, ptr %d, i64 %off
  %off2 = add i64 %off, %sz
  %dst = getelementptr i8, ptr %d, i64 %off2
  %cnt0 = sub i64 %len, %pos
  %cnt = mul i64 %cnt0, %sz
  call ptr @memmove(ptr %dst, ptr %src, i64 %cnt)
  call ptr @memcpy(ptr %src, ptr %e, i64 %sz)
  %l2 = add i64 %len, 1
  store i64 %l2, ptr %lenp
  ret void
}

define void @__niv_remove_at(ptr %l, i64 %k, i64 %sz) {
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %d = load ptr, ptr %datap
  %off = mul i64 %k, %sz
  %dst = getelementptr i8, ptr %d, i64 %off
  %off2 = add i64 %off, %sz
  %src = getelementptr i8, ptr %d, i64 %off2
  %c0 = sub i64 %len, %k
  %c1 = sub i64 %c0, 1
  %cnt = mul i64 %c1, %sz
  call ptr @memmove(ptr %dst, ptr %src, i64 %cnt)
  %l2 = sub i64 %len, 1
  store i64 %l2, ptr %lenp
  ret void
}

define void @__niv_swap(ptr %l, i64 %a, i64 %b, i64 %sz) {
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %d = load ptr, ptr %datap
  %tmp = alloca i8, i64 %sz
  %oa = mul i64 %a, %sz
  %ob = mul i64 %b, %sz
  %pa = getelementptr i8, ptr %d, i64 %oa
  %pb = getelementptr i8, ptr %d, i64 %ob
  call ptr @memcpy(ptr %tmp, ptr %pa, i64 %sz)
  call ptr @memmove(ptr %pa, ptr %pb, i64 %sz)
  call ptr @memcpy(ptr %pb, ptr %tmp, i64 %sz)
  ret void
}

define void @__niv_reverse(ptr %l, i64 %sz) {
entry:
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %len = load i64, ptr %lenp
  %half = sdiv i64 %len, 2
  br label %head
head:
  %i = phi i64 [ 0, %entry ], [ %i2, %body ]
  %c = icmp slt i64 %i, %half
  br i1 %c, label %body, label %done
body:
  %j0 = sub i64 %len, 1
  %j = sub i64 %j0, %i
  call void @__niv_swap(ptr %l, i64 %i, i64 %j, i64 %sz)
  %i2 = add i64 %i, 1
  br label %head
done:
  ret void
}

define void @__niv_truncate(ptr %l, i64 %n) {
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %len = load i64, ptr %lenp
  %neg = icmp slt i64 %n, 0
  %n1 = select i1 %neg, i64 0, i64 %n
  %lt = icmp slt i64 %n1, %len
  %nl = select i1 %lt, i64 %n1, i64 %len
  store i64 %nl, ptr %lenp
  ret void
}

define void @__niv_extend(ptr %l, %List %o, i64 %sz) {
entry:
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %capp = getelementptr %List, ptr %l, i32 0, i32 1
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %cap = load i64, ptr %capp
  %olen = extractvalue %List %o, 0
  %odata = extractvalue %List %o, 2
  %nl = add i64 %len, %olen
  %grow = icmp sgt i64 %nl, %cap
  br i1 %grow, label %g, label %c
g:
  %bytes = mul i64 %nl, %sz
  %old = load ptr, ptr %datap
  %nd = call ptr @realloc(ptr %old, i64 %bytes)
  store ptr %nd, ptr %datap
  store i64 %nl, ptr %capp
  br label %c
c:
  %d = load ptr, ptr %datap
  %off = mul i64 %len, %sz
  %dst = getelementptr i8, ptr %d, i64 %off
  %cb = mul i64 %olen, %sz
  call ptr @memcpy(ptr %dst, ptr %odata, i64 %cb)
  store i64 %nl, ptr %lenp
  ret void
}

define void @__niv_sort(ptr %l, i64 %sz, ptr %cmp) {
  %lenp = getelementptr %List, ptr %l, i32 0, i32 0
  %datap = getelementptr %List, ptr %l, i32 0, i32 2
  %len = load i64, ptr %lenp
  %d = load ptr, ptr %datap
  call void @qsort(ptr %d, i64 %len, i64 %sz, ptr %cmp)
  ret void
}

define i32 @__cmp_i64(ptr %a, ptr %b) {
  %x = load i64, ptr %a
  %y = load i64, ptr %b
  %lt = icmp slt i64 %x, %y
  %gt = icmp sgt i64 %x, %y
  %l = zext i1 %lt to i32
  %g = zext i1 %gt to i32
  %r = sub i32 %g, %l
  ret i32 %r
}
define i32 @__cmp_i64d(ptr %a, ptr %b) {
  %r = call i32 @__cmp_i64(ptr %b, ptr %a)
  ret i32 %r
}
define i32 @__cmp_f64(ptr %a, ptr %b) {
  %x = load double, ptr %a
  %y = load double, ptr %b
  %lt = fcmp olt double %x, %y
  %gt = fcmp ogt double %x, %y
  %l = zext i1 %lt to i32
  %g = zext i1 %gt to i32
  %r = sub i32 %g, %l
  ret i32 %r
}
define i32 @__cmp_f64d(ptr %a, ptr %b) {
  %r = call i32 @__cmp_f64(ptr %b, ptr %a)
  ret i32 %r
}
define i32 @__cmp_str(ptr %a, ptr %b) {
  %x = load ptr, ptr %a
  %y = load ptr, ptr %b
  %r = call i32 @strcmp(ptr %x, ptr %y)
  ret i32 %r
}
define i32 @__cmp_strd(ptr %a, ptr %b) {
  %r = call i32 @__cmp_str(ptr %b, ptr %a)
  ret i32 %r
}
define i32 @__cmp_bool(ptr %a, ptr %b) {
  %x = load i8, ptr %a
  %y = load i8, ptr %b
  %lt = icmp ult i8 %x, %y
  %gt = icmp ugt i8 %x, %y
  %l = zext i1 %lt to i32
  %g = zext i1 %gt to i32
  %r = sub i32 %g, %l
  ret i32 %r
}
define i32 @__cmp_boold(ptr %a, ptr %b) {
  %r = call i32 @__cmp_bool(ptr %b, ptr %a)
  ret i32 %r
}

define void @__niv_sb_init(ptr %sb) {
  %b = call ptr @malloc(i64 64)
  store i8 0, ptr %b
  store ptr %b, ptr %sb
  %lp = getelementptr %SB, ptr %sb, i32 0, i32 1
  store i64 0, ptr %lp
  %cp = getelementptr %SB, ptr %sb, i32 0, i32 2
  store i64 64, ptr %cp
  ret void
}

define void @__niv_sb_add(ptr %sb, ptr %s) {
entry:
  %n = call i64 @strlen(ptr %s)
  %lp = getelementptr %SB, ptr %sb, i32 0, i32 1
  %cp = getelementptr %SB, ptr %sb, i32 0, i32 2
  %buf = load ptr, ptr %sb
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = add i64 %len, %n
  %need1 = add i64 %need, 1
  %grow = icmp sgt i64 %need1, %cap
  br i1 %grow, label %g, label %c
g:
  %c2 = mul i64 %cap, 2
  %big = icmp sgt i64 %c2, %need1
  %nc = select i1 %big, i64 %c2, i64 %need1
  %nb = call ptr @realloc(ptr %buf, i64 %nc)
  store ptr %nb, ptr %sb
  store i64 %nc, ptr %cp
  br label %c
c:
  %b2 = phi ptr [ %buf, %entry ], [ %nb, %g ]
  %dst = getelementptr i8, ptr %b2, i64 %len
  %n1 = add i64 %n, 1
  call ptr @memcpy(ptr %dst, ptr %s, i64 %n1)
  store i64 %need, ptr %lp
  ret void
}

define void @__niv_sb_putc(ptr %sb, i8 %c) {
  %t = alloca [2 x i8]
  store i8 %c, ptr %t
  %t1 = getelementptr i8, ptr %t, i64 1
  store i8 0, ptr %t1
  call void @__niv_sb_add(ptr %sb, ptr %t)
  ret void
}

define void @__niv_sb_quote(ptr %sb, ptr %s) {
entry:
  call void @__niv_sb_putc(ptr %sb, i8 34)
  br label %head
head:
  %p = phi ptr [ %s, %entry ], [ %p2, %next ]
  %c = load i8, ptr %p
  %z = icmp eq i8 %c, 0
  br i1 %z, label %done, label %body
body:
  %isq = icmp eq i8 %c, 34
  br i1 %isq, label %esc_q, label %t1
t1:
  %isb = icmp eq i8 %c, 92
  br i1 %isb, label %esc_b, label %t2
t2:
  %isn = icmp eq i8 %c, 10
  br i1 %isn, label %esc_n, label %t3
t3:
  %isr = icmp eq i8 %c, 13
  br i1 %isr, label %esc_r, label %t4
t4:
  %ist = icmp eq i8 %c, 9
  br i1 %ist, label %esc_t, label %plain
esc_q:
  call void @__niv_sb_add(ptr %sb, ptr @.e_q)
  br label %next
esc_b:
  call void @__niv_sb_add(ptr %sb, ptr @.e_b)
  br label %next
esc_n:
  call void @__niv_sb_add(ptr %sb, ptr @.e_n)
  br label %next
esc_r:
  call void @__niv_sb_add(ptr %sb, ptr @.e_r)
  br label %next
esc_t:
  call void @__niv_sb_add(ptr %sb, ptr @.e_t)
  br label %next
plain:
  call void @__niv_sb_putc(ptr %sb, i8 %c)
  br label %next
next:
  %p2 = getelementptr i8, ptr %p, i64 1
  br label %head
done:
  call void @__niv_sb_putc(ptr %sb, i8 34)
  ret void
}

%struct.List = type { i64, i64, ptr }
%struct.ResI = type { i8, i64, ptr }
%struct.ResF = type { i8, double, ptr }

@.str = private constant [10 x i8] c"slice(): \00", align 1
@.str.1 = private constant [3 x i8] c"..\00", align 1
@.str.2 = private constant [33 x i8] c" does not fit in something with \00", align 1
@.str.3 = private constant [9 x i8] c" item(s)\00", align 1
@__const.nv_slice.seps = private constant [3 x ptr] [ptr @.str.1, ptr @.str.2, ptr @.str.3], align 16
@.str.5 = private constant [24 x i8] c"' is not a whole number\00", align 1
@.str.6 = private constant [18 x i8] c"' is not a number\00", align 1
@.str.7 = private constant [68 x i8] c"pow(): the power cannot be negative for whole numbers - use a Float\00", align 1
@.str.8 = private constant [37 x i8] c"pow(): the result is too big for Int\00", align 1
@.str.9 = private constant [29 x i8] c"first(): the String is empty\00", align 1
@.str.10 = private constant [28 x i8] c"last(): the String is empty\00", align 1
@.str.11 = private constant [25 x i8] c"max(): the list is empty\00", align 1
@.str.12 = private constant [25 x i8] c"min(): the list is empty\00", align 1

; Function Attrs: memory(argmem: readwrite)
define i64 @nv_decode(ptr %0, ptr %1) {
 %3 = load i8, ptr %0, align 1
 %4 = zext i8 %3 to i32
 %5 = icmp sgt i8 %3, -1
 br i1 %5, label %44, label %6

6: ; preds = %2
 %7 = icmp ult i8 %3, -32
 br i1 %7, label %8, label %16

8: ; preds = %6
 %9 = shl i32 %4, 6
 %10 = and i32 %9, 1984
 %11 = getelementptr inbounds i8, ptr %0, i64 1
 %12 = load i8, ptr %11, align 1
 %13 = and i8 %12, 63
 %14 = zext nneg i8 %13 to i32
 %15 = or disjoint i32 %10, %14
 br label %44

16: ; preds = %6
 %17 = icmp ult i8 %3, -16
 %18 = getelementptr inbounds i8, ptr %0, i64 1
 %19 = load i8, ptr %18, align 1
 %20 = and i8 %19, 63
 %21 = zext nneg i8 %20 to i32
 %22 = getelementptr inbounds i8, ptr %0, i64 2
 %23 = load i8, ptr %22, align 1
 %24 = and i8 %23, 63
 %25 = zext nneg i8 %24 to i32
 br i1 %17, label %26, label %32

26: ; preds = %16
 %27 = shl i32 %4, 12
 %28 = and i32 %27, 61440
 %29 = shl i32 %21, 6
 %30 = or disjoint i32 %29, %28
 %31 = or disjoint i32 %30, %25
 br label %44

32: ; preds = %16
 %33 = shl i32 %4, 18
 %34 = and i32 %33, 1835008
 %35 = shl i32 %21, 12
 %36 = or disjoint i32 %35, %34
 %37 = shl i32 %25, 6
 %38 = or disjoint i32 %36, %37
 %39 = getelementptr inbounds i8, ptr %0, i64 3
 %40 = load i8, ptr %39, align 1
 %41 = and i8 %40, 63
 %42 = zext nneg i8 %41 to i32
 %43 = or disjoint i32 %38, %42
 br label %44

44: ; preds = %2, %32, %26, %8
 %45 = phi i32 [ %43, %32 ], [ %31, %26 ], [ %15, %8 ], [ %4, %2 ]
 %46 = phi i64 [ 4, %32 ], [ 3, %26 ], [ 2, %8 ], [ 1, %2 ]
 store i32 %45, ptr %1, align 4
 ret i64 %46
}

; Function Attrs: nocallback memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 , ptr )

; Function Attrs: nocallback memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 , ptr )

; Function Attrs: memory(readwrite, argmem: none)
define ptr @nv_chr_str(i32 %0) {
 %2 = alloca [5 x i8], align 1
 call void @llvm.lifetime.start.p0(i64 5, ptr %2)
 %3 = icmp slt i32 %0, 128
 br i1 %3, label %4, label %6

4: ; preds = %1
 %5 = trunc i32 %0 to i8
 store i8 %5, ptr %2, align 1
 br label %49

6: ; preds = %1
 %7 = icmp slt i32 %0, 2048
 br i1 %7, label %8, label %16

8: ; preds = %6
 %9 = lshr i32 %0, 6
 %10 = trunc i32 %9 to i8
 %11 = or i8 %10, -64
 store i8 %11, ptr %2, align 1
 %12 = trunc i32 %0 to i8
 %13 = and i8 %12, 63
 %14 = or disjoint i8 %13, -128
 %15 = getelementptr inbounds i8, ptr %2, i64 1
 store i8 %14, ptr %15, align 1
 br label %49

16: ; preds = %6
 %17 = icmp slt i32 %0, 65536
 br i1 %17, label %18, label %31

18: ; preds = %16
 %19 = lshr i32 %0, 12
 %20 = trunc i32 %19 to i8
 %21 = or i8 %20, -32
 store i8 %21, ptr %2, align 1
 %22 = lshr i32 %0, 6
 %23 = trunc i32 %22 to i8
 %24 = and i8 %23, 63
 %25 = or disjoint i8 %24, -128
 %26 = getelementptr inbounds i8, ptr %2, i64 1
 store i8 %25, ptr %26, align 1
 %27 = trunc i32 %0 to i8
 %28 = and i8 %27, 63
 %29 = or disjoint i8 %28, -128
 %30 = getelementptr inbounds i8, ptr %2, i64 2
 store i8 %29, ptr %30, align 1
 br label %49

31: ; preds = %16
 %32 = lshr i32 %0, 18
 %33 = trunc i32 %32 to i8
 %34 = or i8 %33, -16
 store i8 %34, ptr %2, align 1
 %35 = lshr i32 %0, 12
 %36 = trunc i32 %35 to i8
 %37 = and i8 %36, 63
 %38 = or disjoint i8 %37, -128
 %39 = getelementptr inbounds i8, ptr %2, i64 1
 store i8 %38, ptr %39, align 1
 %40 = lshr i32 %0, 6
 %41 = trunc i32 %40 to i8
 %42 = and i8 %41, 63
 %43 = or disjoint i8 %42, -128
 %44 = getelementptr inbounds i8, ptr %2, i64 2
 store i8 %43, ptr %44, align 1
 %45 = trunc i32 %0 to i8
 %46 = and i8 %45, 63
 %47 = or disjoint i8 %46, -128
 %48 = getelementptr inbounds i8, ptr %2, i64 3
 store i8 %47, ptr %48, align 1
 br label %49

49: ; preds = %4, %8, %18, %31
 %50 = phi i64 [ 1, %4 ], [ 2, %8 ], [ 3, %18 ], [ 4, %31 ]
 %51 = add i64 %50, 1
 %52 = tail call ptr @malloc(i64 %51)
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %52, ptr align 1 dereferenceable(1) %2, i64 %50, i1 false)
 %53 = getelementptr inbounds i8, ptr %52, i64 %50
 store i8 0, ptr %53, align 1
 call void @llvm.lifetime.end.p0(i64 5, ptr %2)
 ret ptr %52
}

; Function Attrs: memory(readwrite, argmem: none)
define ptr @nv_chr_dbg(i32 %0) {
 %2 = alloca [12 x i8], align 1
 call void @llvm.lifetime.start.p0(i64 12, ptr %2)
 store i8 39, ptr %2, align 1
 switch i32 %0, label %21 [
 i32 10, label %3
 i32 13, label %6
 i32 9, label %9
 i32 92, label %12
 i32 39, label %15
 i32 0, label %18
 ]

3: ; preds = %1
 %4 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %4, align 1
 %5 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 110, ptr %5, align 1
 br label %68

6: ; preds = %1
 %7 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %7, align 1
 %8 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 114, ptr %8, align 1
 br label %68

9: ; preds = %1
 %10 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %10, align 1
 %11 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 116, ptr %11, align 1
 br label %68

12: ; preds = %1
 %13 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %13, align 1
 %14 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 92, ptr %14, align 1
 br label %68

15: ; preds = %1
 %16 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %16, align 1
 %17 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 39, ptr %17, align 1
 br label %68

18: ; preds = %1
 %19 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 1
 store i8 92, ptr %19, align 1
 %20 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 2
 store i8 48, ptr %20, align 1
 br label %68

21: ; preds = %1
 %22 = getelementptr inbounds i8, ptr %2, i64 1
 %23 = icmp slt i32 %0, 128
 br i1 %23, label %24, label %26

24: ; preds = %21
 %25 = trunc i32 %0 to i8
 store i8 %25, ptr %22, align 1
 br label %68

26: ; preds = %21
 %27 = icmp slt i32 %0, 2048
 br i1 %27, label %28, label %36

28: ; preds = %26
 %29 = lshr i32 %0, 6
 %30 = trunc i32 %29 to i8
 %31 = or i8 %30, -64
 store i8 %31, ptr %22, align 1
 %32 = trunc i32 %0 to i8
 %33 = and i8 %32, 63
 %34 = or disjoint i8 %33, -128
 %35 = getelementptr inbounds i8, ptr %2, i64 2
 store i8 %34, ptr %35, align 1
 br label %68

36: ; preds = %26
 %37 = icmp slt i32 %0, 65536
 %38 = getelementptr inbounds i8, ptr %2, i64 2
 br i1 %37, label %39, label %51

39: ; preds = %36
 %40 = lshr i32 %0, 12
 %41 = trunc i32 %40 to i8
 %42 = or i8 %41, -32
 store i8 %42, ptr %22, align 1
 %43 = lshr i32 %0, 6
 %44 = trunc i32 %43 to i8
 %45 = and i8 %44, 63
 %46 = or disjoint i8 %45, -128
 store i8 %46, ptr %38, align 1
 %47 = trunc i32 %0 to i8
 %48 = and i8 %47, 63
 %49 = or disjoint i8 %48, -128
 %50 = getelementptr inbounds i8, ptr %2, i64 3
 store i8 %49, ptr %50, align 1
 br label %68

51: ; preds = %36
 %52 = lshr i32 %0, 18
 %53 = trunc i32 %52 to i8
 %54 = or i8 %53, -16
 store i8 %54, ptr %22, align 1
 %55 = lshr i32 %0, 12
 %56 = trunc i32 %55 to i8
 %57 = and i8 %56, 63
 %58 = or disjoint i8 %57, -128
 store i8 %58, ptr %38, align 1
 %59 = lshr i32 %0, 6
 %60 = trunc i32 %59 to i8
 %61 = and i8 %60, 63
 %62 = or disjoint i8 %61, -128
 %63 = getelementptr inbounds i8, ptr %2, i64 3
 store i8 %62, ptr %63, align 1
 %64 = trunc i32 %0 to i8
 %65 = and i8 %64, 63
 %66 = or disjoint i8 %65, -128
 %67 = getelementptr inbounds i8, ptr %2, i64 4
 store i8 %66, ptr %67, align 1
 br label %68

68: ; preds = %51, %39, %28, %24, %6, %12, %18, %15, %9, %3
 %69 = phi i64 [ 3, %3 ], [ 3, %6 ], [ 3, %9 ], [ 3, %12 ], [ 3, %15 ], [ 3, %18 ], [ 2, %24 ], [ 3, %28 ], [ 4, %39 ], [ 5, %51 ]
 %70 = add i64 %69, 1
 %71 = getelementptr inbounds [12 x i8], ptr %2, i64 0, i64 %69
 store i8 39, ptr %71, align 1
 %72 = add i64 %69, 2
 %73 = tail call ptr @malloc(i64 %72)
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %73, ptr align 1 dereferenceable(1) %2, i64 %70, i1 false)
 %74 = getelementptr inbounds i8, ptr %73, i64 %70
 store i8 0, ptr %74, align 1
 call void @llvm.lifetime.end.p0(i64 12, ptr %2)
 ret ptr %73
}

; Function Attrs: memory(write, argmem: read, inaccessiblemem: readwrite)
define ptr @nv_upper(ptr %0) {
 %2 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %3 = shl i64 %2, 1
 %4 = or disjoint i64 %3, 1
 %5 = tail call ptr @malloc(i64 %4)
 %6 = icmp sgt i64 %2, 0
 br i1 %6, label %7, label %165

7: ; preds = %1, %162
 %8 = phi i64 [ %163, %162 ], [ 0, %1 ]
 %9 = phi i64 [ %55, %162 ], [ 0, %1 ]
 %10 = getelementptr inbounds i8, ptr %0, i64 %9
 %11 = load i8, ptr %10, align 1
 %12 = zext i8 %11 to i32
 %13 = icmp sgt i8 %11, -1
 br i1 %13, label %52, label %14

14: ; preds = %7
 %15 = icmp ult i8 %11, -32
 br i1 %15, label %16, label %24

16: ; preds = %14
 %17 = shl i32 %12, 6
 %18 = and i32 %17, 1984
 %19 = getelementptr inbounds i8, ptr %10, i64 1
 %20 = load i8, ptr %19, align 1
 %21 = and i8 %20, 63
 %22 = zext nneg i8 %21 to i32
 %23 = or disjoint i32 %18, %22
 br label %52

24: ; preds = %14
 %25 = icmp ult i8 %11, -16
 %26 = getelementptr inbounds i8, ptr %10, i64 1
 %27 = load i8, ptr %26, align 1
 %28 = and i8 %27, 63
 %29 = zext nneg i8 %28 to i32
 %30 = getelementptr inbounds i8, ptr %10, i64 2
 %31 = load i8, ptr %30, align 1
 %32 = and i8 %31, 63
 %33 = zext nneg i8 %32 to i32
 br i1 %25, label %34, label %40

34: ; preds = %24
 %35 = shl i32 %12, 12
 %36 = and i32 %35, 61440
 %37 = shl i32 %29, 6
 %38 = or disjoint i32 %37, %36
 %39 = or disjoint i32 %38, %33
 br label %52

40: ; preds = %24
 %41 = shl i32 %12, 18
 %42 = and i32 %41, 1835008
 %43 = shl i32 %29, 12
 %44 = or disjoint i32 %43, %42
 %45 = shl i32 %33, 6
 %46 = or disjoint i32 %44, %45
 %47 = getelementptr inbounds i8, ptr %10, i64 3
 %48 = load i8, ptr %47, align 1
 %49 = and i8 %48, 63
 %50 = zext nneg i8 %49 to i32
 %51 = or disjoint i32 %46, %50
 br label %52

52: ; preds = %7, %16, %34, %40
 %53 = phi i32 [ %23, %16 ], [ %39, %34 ], [ %51, %40 ], [ %12, %7 ]
 %54 = phi i64 [ 2, %16 ], [ 3, %34 ], [ 4, %40 ], [ 1, %7 ]
 %55 = add i64 %54, %9
 %56 = icmp eq i32 %53, 223
 br i1 %56, label %57, label %61

57: ; preds = %52
 %58 = getelementptr inbounds i8, ptr %5, i64 %8
 store i8 83, ptr %58, align 1
 %59 = add i64 %8, 2
 %60 = getelementptr i8, ptr %58, i64 1
 store i8 83, ptr %60, align 1
 br label %162

61: ; preds = %52
 %62 = add i32 %53, -97
 %63 = icmp ult i32 %62, 26
 br i1 %63, label %64, label %66

64: ; preds = %61
 %65 = add i32 %53, -32
 br label %111

66: ; preds = %61
 %67 = icmp slt i32 %53, 128
 br i1 %67, label %111, label %68

68: ; preds = %66
 %69 = add i32 %53, -224
 %70 = icmp ult i32 %69, 31
 %71 = icmp ne i32 %53, 247
 %72 = and i1 %71, %70
 br i1 %72, label %73, label %75

73: ; preds = %68
 %74 = add i32 %53, -32
 br label %111

75: ; preds = %68
 %76 = icmp eq i32 %53, 255
 br i1 %76, label %111, label %77

77: ; preds = %75
 %78 = add i32 %53, -256
 %79 = icmp ult i32 %78, 56
 br i1 %79, label %80, label %82

80: ; preds = %77
 %81 = and i32 %53, 318
 br label %111

82: ; preds = %77
 %83 = add i32 %53, -313
 %84 = icmp ult i32 %83, 16
 br i1 %84, label %85, label %89

85: ; preds = %82
 %86 = and i32 %53, 1
 %87 = add i32 %53, -1
 %88 = add i32 %87, %86
 br label %111

89: ; preds = %82
 %90 = add i32 %53, -330
 %91 = icmp ult i32 %90, 46
 br i1 %91, label %92, label %94

92: ; preds = %89
 %93 = and i32 %53, 382
 br label %111

94: ; preds = %89
 %95 = add i32 %53, -945
 %96 = icmp ult i32 %95, 25
 %97 = icmp ne i32 %53, 962
 %98 = and i1 %97, %96
 br i1 %98, label %99, label %101

99: ; preds = %94
 %100 = add i32 %53, -32
 br label %111

101: ; preds = %94
 %102 = add i32 %53, -1072
 %103 = icmp ult i32 %102, 32
 br i1 %103, label %104, label %106

104: ; preds = %101
 %105 = add i32 %53, -32
 br label %111

106: ; preds = %101
 %107 = and i32 %53, 2147483632
 %108 = icmp eq i32 %107, 1104
 %109 = add i32 %53, -80
 %110 = select i1 %108, i32 %109, i32 %53
 br label %111

111: ; preds = %64, %66, %73, %75, %80, %85, %92, %99, %104, %106
 %112 = phi i32 [ %65, %64 ], [ %74, %73 ], [ %81, %80 ], [ %88, %85 ], [ %93, %92 ], [ %100, %99 ], [ %105, %104 ], [ %53, %66 ], [ 376, %75 ], [ %110, %106 ]
 %113 = getelementptr inbounds i8, ptr %5, i64 %8
 %114 = icmp slt i32 %112, 128
 br i1 %114, label %115, label %117

115: ; preds = %111
 %116 = trunc i32 %112 to i8
 store i8 %116, ptr %113, align 1
 br label %159

117: ; preds = %111
 %118 = icmp slt i32 %112, 2048
 br i1 %118, label %119, label %127

119: ; preds = %117
 %120 = lshr i32 %112, 6
 %121 = trunc i32 %120 to i8
 %122 = or i8 %121, -64
 store i8 %122, ptr %113, align 1
 %123 = trunc i32 %112 to i8
 %124 = and i8 %123, 63
 %125 = or disjoint i8 %124, -128
 %126 = getelementptr inbounds i8, ptr %113, i64 1
 store i8 %125, ptr %126, align 1
 br label %159

127: ; preds = %117
 %128 = icmp slt i32 %112, 65536
 %129 = getelementptr inbounds i8, ptr %113, i64 1
 br i1 %128, label %130, label %142

130: ; preds = %127
 %131 = lshr i32 %112, 12
 %132 = trunc i32 %131 to i8
 %133 = or i8 %132, -32
 store i8 %133, ptr %113, align 1
 %134 = lshr i32 %112, 6
 %135 = trunc i32 %134 to i8
 %136 = and i8 %135, 63
 %137 = or disjoint i8 %136, -128
 store i8 %137, ptr %129, align 1
 %138 = trunc i32 %112 to i8
 %139 = and i8 %138, 63
 %140 = or disjoint i8 %139, -128
 %141 = getelementptr inbounds i8, ptr %113, i64 2
 store i8 %140, ptr %141, align 1
 br label %159

142: ; preds = %127
 %143 = lshr i32 %112, 18
 %144 = trunc i32 %143 to i8
 %145 = or i8 %144, -16
 store i8 %145, ptr %113, align 1
 %146 = lshr i32 %112, 12
 %147 = trunc i32 %146 to i8
 %148 = and i8 %147, 63
 %149 = or disjoint i8 %148, -128
 store i8 %149, ptr %129, align 1
 %150 = lshr i32 %112, 6
 %151 = trunc i32 %150 to i8
 %152 = and i8 %151, 63
 %153 = or disjoint i8 %152, -128
 %154 = getelementptr inbounds i8, ptr %113, i64 2
 store i8 %153, ptr %154, align 1
 %155 = trunc i32 %112 to i8
 %156 = and i8 %155, 63
 %157 = or disjoint i8 %156, -128
 %158 = getelementptr inbounds i8, ptr %113, i64 3
 store i8 %157, ptr %158, align 1
 br label %159

159: ; preds = %115, %119, %130, %142
 %160 = phi i64 [ 1, %115 ], [ 2, %119 ], [ 3, %130 ], [ 4, %142 ]
 %161 = add i64 %160, %8
 br label %162

162: ; preds = %159, %57
 %163 = phi i64 [ %59, %57 ], [ %161, %159 ]
 %164 = icmp slt i64 %55, %2
 br i1 %164, label %7, label %165

165: ; preds = %162, %1
 %166 = phi i64 [ 0, %1 ], [ %163, %162 ]
 %167 = getelementptr inbounds i8, ptr %5, i64 %166
 store i8 0, ptr %167, align 1
 ret ptr %5
}

; Function Attrs: memory(argmem: read)

; Function Attrs: allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: memory(write, argmem: read, inaccessiblemem: readwrite)
define ptr @nv_lower(ptr %0) {
 %2 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %3 = shl i64 %2, 1
 %4 = or disjoint i64 %3, 1
 %5 = tail call ptr @malloc(i64 %4)
 %6 = icmp sgt i64 %2, 0
 br i1 %6, label %7, label %156

7: ; preds = %1, %152
 %8 = phi i64 [ %154, %152 ], [ 0, %1 ]
 %9 = phi i64 [ %55, %152 ], [ 0, %1 ]
 %10 = getelementptr inbounds i8, ptr %0, i64 %9
 %11 = load i8, ptr %10, align 1
 %12 = zext i8 %11 to i32
 %13 = icmp sgt i8 %11, -1
 br i1 %13, label %52, label %14

14: ; preds = %7
 %15 = icmp ult i8 %11, -32
 br i1 %15, label %16, label %24

16: ; preds = %14
 %17 = shl i32 %12, 6
 %18 = and i32 %17, 1984
 %19 = getelementptr inbounds i8, ptr %10, i64 1
 %20 = load i8, ptr %19, align 1
 %21 = and i8 %20, 63
 %22 = zext nneg i8 %21 to i32
 %23 = or disjoint i32 %18, %22
 br label %52

24: ; preds = %14
 %25 = icmp ult i8 %11, -16
 %26 = getelementptr inbounds i8, ptr %10, i64 1
 %27 = load i8, ptr %26, align 1
 %28 = and i8 %27, 63
 %29 = zext nneg i8 %28 to i32
 %30 = getelementptr inbounds i8, ptr %10, i64 2
 %31 = load i8, ptr %30, align 1
 %32 = and i8 %31, 63
 %33 = zext nneg i8 %32 to i32
 br i1 %25, label %34, label %40

34: ; preds = %24
 %35 = shl i32 %12, 12
 %36 = and i32 %35, 61440
 %37 = shl i32 %29, 6
 %38 = or disjoint i32 %37, %36
 %39 = or disjoint i32 %38, %33
 br label %52

40: ; preds = %24
 %41 = shl i32 %12, 18
 %42 = and i32 %41, 1835008
 %43 = shl i32 %29, 12
 %44 = or disjoint i32 %43, %42
 %45 = shl i32 %33, 6
 %46 = or disjoint i32 %44, %45
 %47 = getelementptr inbounds i8, ptr %10, i64 3
 %48 = load i8, ptr %47, align 1
 %49 = and i8 %48, 63
 %50 = zext nneg i8 %49 to i32
 %51 = or disjoint i32 %46, %50
 br label %52

52: ; preds = %7, %16, %34, %40
 %53 = phi i32 [ %23, %16 ], [ %39, %34 ], [ %51, %40 ], [ %12, %7 ]
 %54 = phi i64 [ 2, %16 ], [ 3, %34 ], [ 4, %40 ], [ 1, %7 ]
 %55 = add i64 %54, %9
 %56 = add i32 %53, -65
 %57 = icmp ult i32 %56, 26
 br i1 %57, label %58, label %60

58: ; preds = %52
 %59 = or disjoint i32 %53, 32
 br label %104

60: ; preds = %52
 %61 = icmp slt i32 %53, 128
 br i1 %61, label %104, label %62

62: ; preds = %60
 %63 = add i32 %53, -192
 %64 = icmp ult i32 %63, 31
 %65 = icmp ne i32 %53, 215
 %66 = and i1 %65, %64
 br i1 %66, label %67, label %69

67: ; preds = %62
 %68 = add i32 %53, 32
 br label %104

69: ; preds = %62
 %70 = icmp eq i32 %53, 376
 br i1 %70, label %104, label %71

71: ; preds = %69
 %72 = add i32 %53, -256
 %73 = icmp ult i32 %72, 56
 br i1 %73, label %74, label %76

74: ; preds = %71
 %75 = or i32 %53, 1
 br label %104

76: ; preds = %71
 %77 = add i32 %53, -313
 %78 = icmp ult i32 %77, 16
 br i1 %78, label %79, label %82

79: ; preds = %76
 %80 = and i32 %53, 1
 %81 = add i32 %80, %53
 br label %104

82: ; preds = %76
 %83 = add i32 %53, -330
 %84 = icmp ult i32 %83, 46
 br i1 %84, label %85, label %87

85: ; preds = %82
 %86 = or i32 %53, 1
 br label %104

87: ; preds = %82
 %88 = add i32 %53, -913
 %89 = icmp ult i32 %88, 25
 %90 = icmp ne i32 %53, 930
 %91 = and i1 %90, %89
 br i1 %91, label %92, label %94

92: ; preds = %87
 %93 = add i32 %53, 32
 br label %104

94: ; preds = %87
 %95 = add i32 %53, -1040
 %96 = icmp ult i32 %95, 32
 br i1 %96, label %97, label %99

97: ; preds = %94
 %98 = add i32 %53, 32
 br label %104

99: ; preds = %94
 %100 = and i32 %53, 2147483632
 %101 = icmp eq i32 %100, 1024
 %102 = or disjoint i32 %53, 80
 %103 = select i1 %101, i32 %102, i32 %53
 br label %104

104: ; preds = %58, %60, %67, %69, %74, %79, %85, %92, %97, %99
 %105 = phi i32 [ %59, %58 ], [ %68, %67 ], [ %75, %74 ], [ %81, %79 ], [ %86, %85 ], [ %93, %92 ], [ %98, %97 ], [ %53, %60 ], [ 255, %69 ], [ %103, %99 ]
 %106 = getelementptr inbounds i8, ptr %5, i64 %8
 %107 = icmp slt i32 %105, 128
 br i1 %107, label %108, label %110

108: ; preds = %104
 %109 = trunc i32 %105 to i8
 store i8 %109, ptr %106, align 1
 br label %152

110: ; preds = %104
 %111 = icmp slt i32 %105, 2048
 br i1 %111, label %112, label %120

112: ; preds = %110
 %113 = lshr i32 %105, 6
 %114 = trunc i32 %113 to i8
 %115 = or i8 %114, -64
 store i8 %115, ptr %106, align 1
 %116 = trunc i32 %105 to i8
 %117 = and i8 %116, 63
 %118 = or disjoint i8 %117, -128
 %119 = getelementptr inbounds i8, ptr %106, i64 1
 store i8 %118, ptr %119, align 1
 br label %152

120: ; preds = %110
 %121 = icmp slt i32 %105, 65536
 %122 = getelementptr inbounds i8, ptr %106, i64 1
 br i1 %121, label %123, label %135

123: ; preds = %120
 %124 = lshr i32 %105, 12
 %125 = trunc i32 %124 to i8
 %126 = or i8 %125, -32
 store i8 %126, ptr %106, align 1
 %127 = lshr i32 %105, 6
 %128 = trunc i32 %127 to i8
 %129 = and i8 %128, 63
 %130 = or disjoint i8 %129, -128
 store i8 %130, ptr %122, align 1
 %131 = trunc i32 %105 to i8
 %132 = and i8 %131, 63
 %133 = or disjoint i8 %132, -128
 %134 = getelementptr inbounds i8, ptr %106, i64 2
 store i8 %133, ptr %134, align 1
 br label %152

135: ; preds = %120
 %136 = lshr i32 %105, 18
 %137 = trunc i32 %136 to i8
 %138 = or i8 %137, -16
 store i8 %138, ptr %106, align 1
 %139 = lshr i32 %105, 12
 %140 = trunc i32 %139 to i8
 %141 = and i8 %140, 63
 %142 = or disjoint i8 %141, -128
 store i8 %142, ptr %122, align 1
 %143 = lshr i32 %105, 6
 %144 = trunc i32 %143 to i8
 %145 = and i8 %144, 63
 %146 = or disjoint i8 %145, -128
 %147 = getelementptr inbounds i8, ptr %106, i64 2
 store i8 %146, ptr %147, align 1
 %148 = trunc i32 %105 to i8
 %149 = and i8 %148, 63
 %150 = or disjoint i8 %149, -128
 %151 = getelementptr inbounds i8, ptr %106, i64 3
 store i8 %150, ptr %151, align 1
 br label %152

152: ; preds = %108, %112, %123, %135
 %153 = phi i64 [ 1, %108 ], [ 2, %112 ], [ 3, %123 ], [ 4, %135 ]
 %154 = add i64 %153, %8
 %155 = icmp slt i64 %55, %2
 br i1 %155, label %7, label %156

156: ; preds = %152, %1
 %157 = phi i64 [ 0, %1 ], [ %154, %152 ]
 %158 = getelementptr inbounds i8, ptr %5, i64 %157
 store i8 0, ptr %158, align 1
 ret ptr %5
}

; Function Attrs: 
define ptr @nv_trim_x(ptr %0, i32 %1, i32 %2) {
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %5 = icmp ne i32 %1, 0
 %6 = icmp sgt i64 %4, 0
 %7 = select i1 %5, i1 %6, i1 false
 br i1 %7, label %8, label %21

8: ; preds = %3, %18
 %9 = phi i64 [ %19, %18 ], [ 0, %3 ]
 %10 = getelementptr inbounds i8, ptr %0, i64 %9
 %11 = load i8, ptr %10, align 1
 switch i8 %11, label %12 [
 i8 32, label %15
 i8 12, label %15
 i8 11, label %15
 i8 10, label %15
 i8 9, label %15
 ]

12: ; preds = %8
 %13 = icmp eq i8 %11, 13
 %14 = zext i1 %13 to i32
 br label %15

15: ; preds = %8, %8, %8, %8, %8, %12
 %16 = phi i32 [ 1, %8 ], [ %14, %12 ], [ 1, %8 ], [ 1, %8 ], [ 1, %8 ], [ 1, %8 ]
 %17 = icmp eq i32 %16, 0
 br i1 %17, label %21, label %18

18: ; preds = %15
 %19 = add i64 %9, 1
 %20 = icmp eq i64 %19, %4
 br i1 %20, label %21, label %8

21: ; preds = %18, %15, %3
 %22 = phi i64 [ 0, %3 ], [ %9, %15 ], [ %4, %18 ]
 %23 = icmp eq i32 %2, 0
 br i1 %23, label %40, label %24

24: ; preds = %21
 %25 = getelementptr i8, ptr %0, i64 -1
 %26 = icmp sgt i64 %4, %22
 br i1 %26, label %27, label %40

27: ; preds = %24, %37
 %28 = phi i64 [ %38, %37 ], [ %4, %24 ]
 %29 = getelementptr i8, ptr %25, i64 %28
 %30 = load i8, ptr %29, align 1
 switch i8 %30, label %31 [
 i8 32, label %34
 i8 12, label %34
 i8 11, label %34
 i8 10, label %34
 i8 9, label %34
 ]

31: ; preds = %27
 %32 = icmp eq i8 %30, 13
 %33 = zext i1 %32 to i32
 br label %34

34: ; preds = %27, %27, %27, %27, %27, %31
 %35 = phi i32 [ 1, %27 ], [ %33, %31 ], [ 1, %27 ], [ 1, %27 ], [ 1, %27 ], [ 1, %27 ]
 %36 = icmp eq i32 %35, 0
 br i1 %36, label %40, label %37

37: ; preds = %34
 %38 = add i64 %28, -1
 %39 = icmp sgt i64 %38, %22
 br i1 %39, label %27, label %40

40: ; preds = %37, %34, %24, %21
 %41 = phi i64 [ %4, %21 ], [ %4, %24 ], [ %28, %34 ], [ %22, %37 ]
 %42 = getelementptr inbounds i8, ptr %0, i64 %22
 %43 = sub i64 %41, %22
 %44 = add i64 %43, 1
 %45 = tail call ptr @malloc(i64 %44)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %45, ptr align 1 %42, i64 %43, i1 false)
 %46 = getelementptr inbounds i8, ptr %45, i64 %43
 store i8 0, ptr %46, align 1
 ret ptr %45
}

; Function Attrs: 
define void @nv_words(ptr %0, ptr %1) {
 %3 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 1
 %4 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 tail call void @llvm.memset.p0.i64(ptr align 8 dereferenceable(24) %0, i8 0, i64 24, i1 false)
 %5 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %6 = icmp sgt i64 %5, 0
 br i1 %6, label %7, label %65

7: ; preds = %2, %21
 %8 = phi i1 [ %22, %21 ], [ true, %2 ]
 %9 = phi i64 [ %23, %21 ], [ 0, %2 ]
 %10 = getelementptr inbounds i8, ptr %1, i64 %9
 %11 = load i8, ptr %10, align 1
 switch i8 %11, label %12 [
 i8 32, label %15
 i8 12, label %15
 i8 11, label %15
 i8 10, label %15
 i8 9, label %15
 ]

12: ; preds = %7
 %13 = icmp eq i8 %11, 13
 %14 = zext i1 %13 to i32
 br label %15

15: ; preds = %7, %7, %7, %7, %7, %12
 %16 = phi i32 [ 1, %7 ], [ %14, %12 ], [ 1, %7 ], [ 1, %7 ], [ 1, %7 ], [ 1, %7 ]
 %17 = icmp eq i32 %16, 0
 br i1 %17, label %24, label %18

18: ; preds = %15
 %19 = add i64 %9, 1
 %20 = icmp slt i64 %19, %5
 br i1 %20, label %21, label %65

21: ; preds = %18, %57
 %22 = phi i1 [ %20, %18 ], [ true, %57 ]
 %23 = phi i64 [ %19, %18 ], [ %41, %57 ]
 br label %7

24: ; preds = %15
 br i1 %8, label %25, label %65

25: ; preds = %24
 %26 = icmp slt i64 %9, %5
 br i1 %26, label %27, label %40

27: ; preds = %25, %37
 %28 = phi i64 [ %38, %37 ], [ %9, %25 ]
 %29 = getelementptr inbounds i8, ptr %1, i64 %28
 %30 = load i8, ptr %29, align 1
 switch i8 %30, label %31 [
 i8 32, label %34
 i8 12, label %34
 i8 11, label %34
 i8 10, label %34
 i8 9, label %34
 ]

31: ; preds = %27
 %32 = icmp eq i8 %30, 13
 %33 = zext i1 %32 to i32
 br label %34

34: ; preds = %27, %27, %27, %27, %27, %31
 %35 = phi i32 [ 1, %27 ], [ %33, %31 ], [ 1, %27 ], [ 1, %27 ], [ 1, %27 ], [ 1, %27 ]
 %36 = icmp eq i32 %35, 0
 br i1 %36, label %37, label %40

37: ; preds = %34
 %38 = add i64 %28, 1
 %39 = icmp slt i64 %38, %5
 br i1 %39, label %27, label %40

40: ; preds = %34, %37, %25
 %41 = phi i64 [ %9, %25 ], [ %28, %34 ], [ %5, %37 ]
 %42 = getelementptr inbounds i8, ptr %1, i64 %9
 %43 = sub i64 %41, %9
 %44 = add i64 %43, 1
 %45 = tail call ptr @malloc(i64 %44)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %45, ptr align 1 %42, i64 %43, i1 false)
 %46 = getelementptr inbounds i8, ptr %45, i64 %43
 store i8 0, ptr %46, align 1
 %47 = load i64, ptr %0, align 8
 %48 = load i64, ptr %3, align 8
 %49 = icmp slt i64 %47, %48
 br i1 %49, label %57, label %50

50: ; preds = %40
 %51 = icmp slt i64 %48, 2
 %52 = shl i64 %48, 1
 %53 = select i1 %51, i64 4, i64 %52
 %54 = load ptr, ptr %4, align 8
 %55 = shl i64 %53, 3
 %56 = tail call ptr @realloc(ptr %54, i64 %55)
 store ptr %56, ptr %4, align 8
 store i64 %53, ptr %3, align 8
 br label %57

57: ; preds = %40, %50
 %58 = load ptr, ptr %4, align 8
 %59 = load i64, ptr %0, align 8
 %60 = shl i64 %59, 3
 %61 = getelementptr inbounds i8, ptr %58, i64 %60
 store ptr %45, ptr %61, align 1
 %62 = load i64, ptr %0, align 8
 %63 = add i64 %62, 1
 store i64 %63, ptr %0, align 8
 %64 = icmp slt i64 %41, %5
 br i1 %64, label %21, label %65

65: ; preds = %57, %24, %18, %2
 ret void
}

; Function Attrs: 
define void @nv_split(ptr %0, ptr %1, ptr %2) {
 %4 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 1
 %5 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 tail call void @llvm.memset.p0.i64(ptr align 8 dereferenceable(24) %0, i8 0, i64 24, i1 false)
 %6 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %7 = icmp eq i64 %6, 0
 br i1 %7, label %8, label %45

8: ; preds = %3
 %9 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %10 = icmp sgt i64 %9, 0
 br i1 %10, label %11, label %98

11: ; preds = %8, %36
 %12 = phi i64 [ %43, %36 ], [ 0, %8 ]
 %13 = getelementptr inbounds i8, ptr %1, i64 %12
 %14 = load i8, ptr %13, align 1
 %15 = icmp sgt i8 %14, -1
 br i1 %15, label %21, label %16

16: ; preds = %11
 %17 = icmp ult i8 %14, -32
 br i1 %17, label %21, label %18

18: ; preds = %16
 %19 = icmp ult i8 %14, -16
 %20 = select i1 %19, i64 3, i64 4
 br label %21

21: ; preds = %18, %16, %11
 %22 = phi i64 [ 1, %11 ], [ 2, %16 ], [ %20, %18 ]
 %23 = add i64 %22, 1
 %24 = tail call ptr @malloc(i64 %23)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %24, ptr align 1 dereferenceable(1) %13, i64 %22, i1 false)
 %25 = getelementptr inbounds i8, ptr %24, i64 %22
 store i8 0, ptr %25, align 1
 %26 = load i64, ptr %0, align 8
 %27 = load i64, ptr %4, align 8
 %28 = icmp slt i64 %26, %27
 br i1 %28, label %36, label %29

29: ; preds = %21
 %30 = icmp slt i64 %27, 2
 %31 = shl i64 %27, 1
 %32 = select i1 %30, i64 4, i64 %31
 %33 = load ptr, ptr %5, align 8
 %34 = shl i64 %32, 3
 %35 = tail call ptr @realloc(ptr %33, i64 %34)
 store ptr %35, ptr %5, align 8
 store i64 %32, ptr %4, align 8
 br label %36

36: ; preds = %21, %29
 %37 = load ptr, ptr %5, align 8
 %38 = load i64, ptr %0, align 8
 %39 = shl i64 %38, 3
 %40 = getelementptr inbounds i8, ptr %37, i64 %39
 store ptr %24, ptr %40, align 1
 %41 = load i64, ptr %0, align 8
 %42 = add i64 %41, 1
 store i64 %42, ptr %0, align 8
 %43 = add i64 %22, %12
 %44 = icmp slt i64 %43, %9
 br i1 %44, label %11, label %98

45: ; preds = %3, %96
 %46 = phi ptr [ %97, %96 ], [ %1, %3 ]
 %47 = tail call ptr @strstr(ptr dereferenceable(1) %46, ptr dereferenceable(1) %2)
 %48 = icmp eq ptr %47, null
 br i1 %48, label %49, label %71

49: ; preds = %45
 %50 = tail call i64 @strlen(ptr dereferenceable(1) %46)
 %51 = add i64 %50, 1
 %52 = tail call ptr @malloc(i64 %51)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %52, ptr align 1 %46, i64 %50, i1 false)
 %53 = getelementptr inbounds i8, ptr %52, i64 %50
 store i8 0, ptr %53, align 1
 %54 = load i64, ptr %0, align 8
 %55 = load i64, ptr %4, align 8
 %56 = icmp slt i64 %54, %55
 br i1 %56, label %64, label %57

57: ; preds = %49
 %58 = icmp slt i64 %55, 2
 %59 = shl i64 %55, 1
 %60 = select i1 %58, i64 4, i64 %59
 %61 = load ptr, ptr %5, align 8
 %62 = shl i64 %60, 3
 %63 = tail call ptr @realloc(ptr %61, i64 %62)
 store ptr %63, ptr %5, align 8
 store i64 %60, ptr %4, align 8
 br label %64

64: ; preds = %49, %57
 %65 = load ptr, ptr %5, align 8
 %66 = load i64, ptr %0, align 8
 %67 = shl i64 %66, 3
 %68 = getelementptr inbounds i8, ptr %65, i64 %67
 store ptr %52, ptr %68, align 1
 %69 = load i64, ptr %0, align 8
 %70 = add i64 %69, 1
 store i64 %70, ptr %0, align 8
 br label %96

71: ; preds = %45
 %72 = ptrtoint ptr %47 to i64
 %73 = ptrtoint ptr %46 to i64
 %74 = sub i64 %72, %73
 %75 = add i64 %74, 1
 %76 = tail call ptr @malloc(i64 %75)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %76, ptr align 1 %46, i64 %74, i1 false)
 %77 = getelementptr inbounds i8, ptr %76, i64 %74
 store i8 0, ptr %77, align 1
 %78 = load i64, ptr %0, align 8
 %79 = load i64, ptr %4, align 8
 %80 = icmp slt i64 %78, %79
 br i1 %80, label %88, label %81

81: ; preds = %71
 %82 = icmp slt i64 %79, 2
 %83 = shl i64 %79, 1
 %84 = select i1 %82, i64 4, i64 %83
 %85 = load ptr, ptr %5, align 8
 %86 = shl i64 %84, 3
 %87 = tail call ptr @realloc(ptr %85, i64 %86)
 store ptr %87, ptr %5, align 8
 store i64 %84, ptr %4, align 8
 br label %88

88: ; preds = %71, %81
 %89 = load ptr, ptr %5, align 8
 %90 = load i64, ptr %0, align 8
 %91 = shl i64 %90, 3
 %92 = getelementptr inbounds i8, ptr %89, i64 %91
 store ptr %76, ptr %92, align 1
 %93 = load i64, ptr %0, align 8
 %94 = add i64 %93, 1
 store i64 %94, ptr %0, align 8
 %95 = getelementptr inbounds i8, ptr %47, i64 %6
 br label %96

96: ; preds = %88, %64
 %97 = phi ptr [ %95, %88 ], [ %46, %64 ]
 br i1 %48, label %98, label %45

98: ; preds = %96, %36, %8
 ret void
}

; Function Attrs: memory(argmem: read)

; Function Attrs: 
define void @nv_chars(ptr %0, ptr %1) {
 %3 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 1
 %4 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 tail call void @llvm.memset.p0.i64(ptr align 8 dereferenceable(24) %0, i8 0, i64 24, i1 false)
 %5 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %6 = icmp sgt i64 %5, 0
 br i1 %6, label %7, label %73

7: ; preds = %2, %64
 %8 = phi i64 [ %71, %64 ], [ 0, %2 ]
 %9 = getelementptr inbounds i8, ptr %1, i64 %8
 %10 = load i8, ptr %9, align 1
 %11 = zext i8 %10 to i32
 %12 = icmp sgt i8 %10, -1
 br i1 %12, label %51, label %13

13: ; preds = %7
 %14 = icmp ult i8 %10, -32
 br i1 %14, label %15, label %23

15: ; preds = %13
 %16 = shl i32 %11, 6
 %17 = and i32 %16, 1984
 %18 = getelementptr inbounds i8, ptr %9, i64 1
 %19 = load i8, ptr %18, align 1
 %20 = and i8 %19, 63
 %21 = zext nneg i8 %20 to i32
 %22 = or disjoint i32 %17, %21
 br label %51

23: ; preds = %13
 %24 = icmp ult i8 %10, -16
 %25 = getelementptr inbounds i8, ptr %9, i64 1
 %26 = load i8, ptr %25, align 1
 %27 = and i8 %26, 63
 %28 = zext nneg i8 %27 to i32
 %29 = getelementptr inbounds i8, ptr %9, i64 2
 %30 = load i8, ptr %29, align 1
 %31 = and i8 %30, 63
 %32 = zext nneg i8 %31 to i32
 br i1 %24, label %33, label %39

33: ; preds = %23
 %34 = shl i32 %11, 12
 %35 = and i32 %34, 61440
 %36 = shl i32 %28, 6
 %37 = or disjoint i32 %36, %35
 %38 = or disjoint i32 %37, %32
 br label %51

39: ; preds = %23
 %40 = shl i32 %11, 18
 %41 = and i32 %40, 1835008
 %42 = shl i32 %28, 12
 %43 = or disjoint i32 %42, %41
 %44 = shl i32 %32, 6
 %45 = or disjoint i32 %43, %44
 %46 = getelementptr inbounds i8, ptr %9, i64 3
 %47 = load i8, ptr %46, align 1
 %48 = and i8 %47, 63
 %49 = zext nneg i8 %48 to i32
 %50 = or disjoint i32 %45, %49
 br label %51

51: ; preds = %7, %15, %33, %39
 %52 = phi i32 [ %22, %15 ], [ %38, %33 ], [ %50, %39 ], [ %11, %7 ]
 %53 = phi i64 [ 2, %15 ], [ 3, %33 ], [ 4, %39 ], [ 1, %7 ]
 %54 = load i64, ptr %0, align 8
 %55 = load i64, ptr %3, align 8
 %56 = icmp slt i64 %54, %55
 br i1 %56, label %64, label %57

57: ; preds = %51
 %58 = icmp slt i64 %55, 2
 %59 = shl i64 %55, 1
 %60 = select i1 %58, i64 4, i64 %59
 %61 = load ptr, ptr %4, align 8
 %62 = shl i64 %60, 2
 %63 = tail call ptr @realloc(ptr %61, i64 %62)
 store ptr %63, ptr %4, align 8
 store i64 %60, ptr %3, align 8
 br label %64

64: ; preds = %51, %57
 %65 = load ptr, ptr %4, align 8
 %66 = load i64, ptr %0, align 8
 %67 = shl i64 %66, 2
 %68 = getelementptr inbounds i8, ptr %65, i64 %67
 store i32 %52, ptr %68, align 1
 %69 = load i64, ptr %0, align 8
 %70 = add i64 %69, 1
 store i64 %70, ptr %0, align 8
 %71 = add i64 %53, %8
 %72 = icmp slt i64 %71, %5
 br i1 %72, label %7, label %73

73: ; preds = %64, %2
 ret void
}

; Function Attrs: 
define ptr @nv_replace(ptr %0, ptr %1, ptr %2) {
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %5 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %6 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %7 = add i64 %6, 1
 %8 = mul i64 %7, %4
 %9 = add i64 %8, %6
 %10 = icmp slt i64 %5, 1
 %11 = icmp sle i64 %6, %5
 %12 = xor i1 %10, true
 %13 = select i1 %12, i1 %11, i1 false
 %14 = or i1 %10, %13
 %15 = select i1 %13, i64 %4, i64 %9
 br i1 %14, label %21, label %16

16: ; preds = %3
 %17 = sdiv i64 %4, %5
 %18 = add i64 %17, 1
 %19 = mul i64 %18, %6
 %20 = add i64 %19, %4
 br label %21

21: ; preds = %3, %16
 %22 = phi i64 [ %20, %16 ], [ %15, %3 ]
 %23 = add i64 %22, 16
 %24 = tail call ptr @malloc(i64 %23)
 %25 = icmp eq i64 %5, 0
 br i1 %25, label %26, label %51

26: ; preds = %21
 %27 = icmp sgt i64 %4, 0
 br i1 %27, label %28, label %47

28: ; preds = %26, %39
 %29 = phi i64 [ %44, %39 ], [ 0, %26 ]
 %30 = phi i64 [ %45, %39 ], [ 0, %26 ]
 %31 = getelementptr inbounds i8, ptr %0, i64 %30
 %32 = load i8, ptr %31, align 1
 %33 = icmp sgt i8 %32, -1
 br i1 %33, label %39, label %34

34: ; preds = %28
 %35 = icmp ult i8 %32, -32
 br i1 %35, label %39, label %36

36: ; preds = %34
 %37 = icmp ult i8 %32, -16
 %38 = select i1 %37, i64 3, i64 4
 br label %39

39: ; preds = %36, %34, %28
 %40 = phi i64 [ 1, %28 ], [ 2, %34 ], [ %38, %36 ]
 %41 = getelementptr inbounds i8, ptr %24, i64 %29
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %41, ptr align 1 %2, i64 %6, i1 false)
 %42 = add i64 %29, %6
 %43 = getelementptr inbounds i8, ptr %24, i64 %42
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %43, ptr align 1 dereferenceable(1) %31, i64 %40, i1 false)
 %44 = add i64 %40, %42
 %45 = add i64 %40, %30
 %46 = icmp slt i64 %45, %4
 br i1 %46, label %28, label %47

47: ; preds = %39, %26
 %48 = phi i64 [ 0, %26 ], [ %44, %39 ]
 %49 = getelementptr i8, ptr %24, i64 %48
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %49, ptr align 1 %2, i64 %6, i1 false)
 %50 = getelementptr i8, ptr %49, i64 %6
 br label %74

51: ; preds = %21, %69
 %52 = phi i64 [ %70, %69 ], [ 0, %21 ]
 %53 = phi ptr [ %71, %69 ], [ %0, %21 ]
 %54 = tail call ptr @strstr(ptr dereferenceable(1) %53, ptr dereferenceable(1) %1)
 %55 = icmp eq ptr %54, null
 br i1 %55, label %56, label %60

56: ; preds = %51
 %57 = tail call i64 @strlen(ptr dereferenceable(1) %53)
 %58 = getelementptr inbounds i8, ptr %24, i64 %52
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %58, ptr align 1 %53, i64 %57, i1 false)
 %59 = add i64 %57, %52
 br label %69

60: ; preds = %51
 %61 = getelementptr inbounds i8, ptr %24, i64 %52
 %62 = ptrtoint ptr %54 to i64
 %63 = ptrtoint ptr %53 to i64
 %64 = sub i64 %62, %63
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %61, ptr align 1 %53, i64 %64, i1 false)
 %65 = add i64 %64, %52
 %66 = getelementptr inbounds i8, ptr %24, i64 %65
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %66, ptr align 1 %2, i64 %6, i1 false)
 %67 = add i64 %65, %6
 %68 = getelementptr inbounds i8, ptr %54, i64 %5
 br label %69

69: ; preds = %60, %56
 %70 = phi i64 [ %67, %60 ], [ %59, %56 ]
 %71 = phi ptr [ %68, %60 ], [ %53, %56 ]
 br i1 %55, label %72, label %51

72: ; preds = %69
 %73 = getelementptr inbounds i8, ptr %24, i64 %70
 br label %74

74: ; preds = %72, %47
 %75 = phi ptr [ %73, %72 ], [ %50, %47 ]
 store i8 0, ptr %75, align 1
 ret ptr %24
}

; Function Attrs: nocallback memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr , ptr , i64, i1 )

; Function Attrs: memory(argmem: read)
define i32 @nv_starts(ptr %0, ptr %1) {
 %3 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %4 = icmp slt i64 %3, 1
 br i1 %4, label %21, label %5

5: ; preds = %2
 %6 = load i8, ptr %0, align 1
 %7 = load i8, ptr %1, align 1
 %8 = icmp eq i8 %6, %7
 br i1 %8, label %9, label %21

9: ; preds = %5, %13
 %10 = phi i64 [ %11, %13 ], [ 0, %5 ]
 %11 = add i64 %10, 1
 %12 = icmp eq i64 %11, %3
 br i1 %12, label %19, label %13

13: ; preds = %9
 %14 = getelementptr inbounds i8, ptr %0, i64 %11
 %15 = load i8, ptr %14, align 1
 %16 = getelementptr inbounds i8, ptr %1, i64 %11
 %17 = load i8, ptr %16, align 1
 %18 = icmp eq i8 %15, %17
 br i1 %18, label %9, label %19

19: ; preds = %9, %13
 %20 = icmp sge i64 %11, %3
 br label %21

21: ; preds = %19, %5, %2
 %22 = phi i1 [ %4, %2 ], [ %4, %5 ], [ %20, %19 ]
 %23 = zext i1 %22 to i32
 ret i32 %23
}

; Function Attrs: memory(argmem: read)
define i32 @nv_ends(ptr %0, ptr %1) {
 %3 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %5 = icmp sgt i64 %4, %3
 br i1 %5, label %29, label %6

6: ; preds = %2
 %7 = sub i64 %3, %4
 %8 = getelementptr i8, ptr %0, i64 %7
 %9 = icmp slt i64 %4, 1
 br i1 %9, label %26, label %10

10: ; preds = %6
 %11 = load i8, ptr %8, align 1
 %12 = load i8, ptr %1, align 1
 %13 = icmp eq i8 %11, %12
 br i1 %13, label %14, label %26

14: ; preds = %10, %18
 %15 = phi i64 [ %16, %18 ], [ 0, %10 ]
 %16 = add i64 %15, 1
 %17 = icmp eq i64 %16, %4
 br i1 %17, label %24, label %18

18: ; preds = %14
 %19 = getelementptr i8, ptr %8, i64 %16
 %20 = load i8, ptr %19, align 1
 %21 = getelementptr inbounds i8, ptr %1, i64 %16
 %22 = load i8, ptr %21, align 1
 %23 = icmp eq i8 %20, %22
 br i1 %23, label %14, label %24

24: ; preds = %14, %18
 %25 = icmp sge i64 %16, %4
 br label %26

26: ; preds = %24, %10, %6
 %27 = phi i1 [ %9, %6 ], [ %9, %10 ], [ %25, %24 ]
 %28 = zext i1 %27 to i32
 br label %29

29: ; preds = %26, %2
 %30 = phi i32 [ 0, %2 ], [ %28, %26 ]
 ret i32 %30
}

; Function Attrs: memory(read, inaccessiblemem: none)
define i64 @nv_find(ptr %0, ptr %1) {
 %3 = tail call ptr @strstr(ptr dereferenceable(1) %0, ptr dereferenceable(1) %1)
 %4 = icmp eq ptr %3, null
 br i1 %4, label %17, label %5

5: ; preds = %2
 %6 = icmp ugt ptr %3, %0
 br i1 %6, label %7, label %17

7: ; preds = %5, %7
 %8 = phi ptr [ %15, %7 ], [ %0, %5 ]
 %9 = phi i64 [ %14, %7 ], [ 0, %5 ]
 %10 = load i8, ptr %8, align 1
 %11 = and i8 %10, -64
 %12 = icmp ne i8 %11, -128
 %13 = zext i1 %12 to i64
 %14 = add i64 %9, %13
 %15 = getelementptr inbounds i8, ptr %8, i64 1
 %16 = icmp eq ptr %15, %3
 br i1 %16, label %17, label %7

17: ; preds = %7, %5, %2
 %18 = phi i64 [ -1, %2 ], [ 0, %5 ], [ %14, %7 ]
 ret i64 %18
}

; Function Attrs: memory(read, inaccessiblemem: none)
define i64 @nv_count(ptr %0, ptr %1) {
 %3 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %4 = icmp eq i64 %3, 0
 br i1 %4, label %5, label %21

5: ; preds = %2
 %6 = load i8, ptr %0, align 1
 %7 = icmp eq i8 %6, 0
 br i1 %7, label %30, label %8

8: ; preds = %5, %8
 %9 = phi i8 [ %17, %8 ], [ %6, %5 ]
 %10 = phi i64 [ %15, %8 ], [ 0, %5 ]
 %11 = phi ptr [ %16, %8 ], [ %0, %5 ]
 %12 = and i8 %9, -64
 %13 = icmp ne i8 %12, -128
 %14 = zext i1 %13 to i64
 %15 = add i64 %10, %14
 %16 = getelementptr inbounds i8, ptr %11, i64 1
 %17 = load i8, ptr %16, align 1
 %18 = icmp eq i8 %17, 0
 br i1 %18, label %19, label %8

19: ; preds = %8
 %20 = add i64 %15, 1
 br label %30

21: ; preds = %2, %21
 %22 = phi i64 [ %28, %21 ], [ 0, %2 ]
 %23 = phi ptr [ %29, %21 ], [ %0, %2 ]
 %24 = tail call ptr @strstr(ptr dereferenceable(1) %23, ptr dereferenceable(1) %1)
 %25 = icmp ne ptr %24, null
 %26 = getelementptr inbounds i8, ptr %24, i64 %3
 %27 = zext i1 %25 to i64
 %28 = add i64 %22, %27
 %29 = select i1 %25, ptr %26, ptr %23
 br i1 %25, label %21, label %30

30: ; preds = %21, %5, %19
 %31 = phi i64 [ 1, %5 ], [ %20, %19 ], [ %28, %21 ]
 ret i64 %31
}

; Function Attrs: 
define ptr @nv_repeat(ptr %0, i64 %1) {
 %3 = tail call i64 @llvm.smax.i64(i64 %1, i64 0)
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %5 = mul i64 %4, %3
 %6 = add i64 %5, 1
 %7 = tail call ptr @malloc(i64 %6)
 %8 = icmp sgt i64 %1, 0
 br i1 %8, label %11, label %9

9: ; preds = %11, %2
 %10 = getelementptr inbounds i8, ptr %7, i64 %5
 store i8 0, ptr %10, align 1
 ret ptr %7

11: ; preds = %2, %11
 %12 = phi i64 [ %15, %11 ], [ 0, %2 ]
 %13 = mul i64 %12, %4
 %14 = getelementptr inbounds i8, ptr %7, i64 %13
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %14, ptr align 1 %0, i64 %4, i1 false)
 %15 = add i64 %12, 1
 %16 = icmp eq i64 %15, %1
 br i1 %16, label %9, label %11
}

; Function Attrs: 
define ptr @nv_reverse(ptr %0) {
 %2 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %3 = add i64 %2, 1
 %4 = tail call ptr @malloc(i64 %3)
 %5 = icmp sgt i64 %2, 0
 br i1 %5, label %6, label %23

6: ; preds = %1, %17
 %7 = phi i64 [ %21, %17 ], [ 0, %1 ]
 %8 = phi i64 [ %19, %17 ], [ %2, %1 ]
 %9 = getelementptr inbounds i8, ptr %0, i64 %7
 %10 = load i8, ptr %9, align 1
 %11 = icmp sgt i8 %10, -1
 br i1 %11, label %17, label %12

12: ; preds = %6
 %13 = icmp ult i8 %10, -32
 br i1 %13, label %17, label %14

14: ; preds = %12
 %15 = icmp ult i8 %10, -16
 %16 = select i1 %15, i64 3, i64 4
 br label %17

17: ; preds = %14, %12, %6
 %18 = phi i64 [ 1, %6 ], [ 2, %12 ], [ %16, %14 ]
 %19 = sub i64 %8, %18
 %20 = getelementptr inbounds i8, ptr %4, i64 %19
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %20, ptr align 1 dereferenceable(1) %9, i64 %18, i1 false)
 %21 = add i64 %18, %7
 %22 = icmp slt i64 %21, %2
 br i1 %22, label %6, label %23

23: ; preds = %17, %1
 %24 = getelementptr inbounds i8, ptr %4, i64 %2
 store i8 0, ptr %24, align 1
 ret ptr %4
}



; Function Attrs: 
define ptr @nv_msg_quoted(ptr %0, ptr %1, ptr %2) {
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %5 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %6 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %7 = add i64 %5, %4
 %8 = add i64 %7, %6
 %9 = add i64 %8, 1
 %10 = tail call ptr @malloc(i64 %9)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %10, ptr align 1 %0, i64 %4, i1 false)
 %11 = getelementptr inbounds i8, ptr %10, i64 %4
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %11, ptr align 1 %1, i64 %5, i1 false)
 %12 = getelementptr inbounds i8, ptr %11, i64 %5
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %12, ptr align 1 %2, i64 %6, i1 false)
 %13 = getelementptr inbounds i8, ptr %10, i64 %8
 store i8 0, ptr %13, align 1
 ret ptr %10
}

; Function Attrs: 
define void @nv_parse_int(ptr %0, ptr %1) {
 br label %3

3: ; preds = %9, %2
 %4 = phi ptr [ %1, %2 ], [ %12, %9 ]
 %5 = load i8, ptr %4, align 1
 switch i8 %5, label %6 [
 i8 32, label %9
 i8 12, label %9
 i8 11, label %9
 i8 10, label %9
 i8 9, label %9
 ]

6: ; preds = %3
 %7 = icmp eq i8 %5, 13
 %8 = zext i1 %7 to i32
 br label %9

9: ; preds = %3, %3, %3, %3, %3, %6
 %10 = phi i32 [ 1, %3 ], [ %8, %6 ], [ 1, %3 ], [ 1, %3 ], [ 1, %3 ], [ 1, %3 ]
 %11 = icmp eq i32 %10, 0
 %12 = getelementptr inbounds i8, ptr %4, i64 1
 br i1 %11, label %13, label %3

13: ; preds = %9
 %14 = tail call i64 @strlen(ptr dereferenceable(1) %4)
 %15 = tail call i64 @llvm.smin.i64(i64 %14, i64 0)
 br label %16

16: ; preds = %26, %13
 %17 = phi i64 [ %14, %13 ], [ %20, %26 ]
 %18 = icmp sgt i64 %17, 0
 br i1 %18, label %19, label %32

19: ; preds = %16
 %20 = add i64 %17, -1
 %21 = getelementptr inbounds i8, ptr %4, i64 %20
 %22 = load i8, ptr %21, align 1
 switch i8 %22, label %23 [
 i8 32, label %26
 i8 12, label %26
 i8 11, label %26
 i8 10, label %26
 i8 9, label %26
 ]

23: ; preds = %19
 %24 = icmp eq i8 %22, 13
 %25 = zext i1 %24 to i32
 br label %26

26: ; preds = %19, %19, %19, %19, %19, %23
 %27 = phi i32 [ 1, %19 ], [ %25, %23 ], [ 1, %19 ], [ 1, %19 ], [ 1, %19 ], [ 1, %19 ]
 %28 = icmp eq i32 %27, 0
 br i1 %28, label %29, label %16

29: ; preds = %26
 switch i8 %5, label %32 [
 i8 43, label %30
 i8 45, label %30
 ]

30: ; preds = %29, %29
 %31 = icmp ne i8 %5, 45
 br label %32

32: ; preds = %16, %29, %30
 %33 = phi i64 [ %17, %30 ], [ %17, %29 ], [ %15, %16 ]
 %34 = phi i64 [ 1, %30 ], [ 0, %29 ], [ 0, %16 ]
 %35 = phi i1 [ %31, %30 ], [ true, %29 ], [ true, %16 ]
 %36 = icmp slt i64 %34, %33
 br i1 %36, label %41, label %57

37: ; preds = %48
 %38 = add i64 %42, 1
 %39 = icmp slt i64 %38, %33
 %40 = and i1 %53, %39
 br i1 %40, label %41, label %57

41: ; preds = %32, %37
 %42 = phi i64 [ %38, %37 ], [ %34, %32 ]
 %43 = phi i64 [ %56, %37 ], [ 0, %32 ]
 %44 = getelementptr inbounds i8, ptr %4, i64 %42
 %45 = load i8, ptr %44, align 1
 %46 = add i8 %45, -58
 %47 = icmp ult i8 %46, -10
 br i1 %47, label %57, label %48

48: ; preds = %41
 %49 = add i8 %45, -48
 %50 = zext nneg i8 %49 to i64
 %51 = xor i64 %50, -1
 %52 = udiv i64 %51, 10
 %53 = icmp ule i64 %43, %52
 %54 = mul i64 %43, 10
 %55 = add i64 %54, %50
 %56 = select i1 %53, i64 %55, i64 %43
 br i1 %53, label %37, label %57

57: ; preds = %48, %37, %41, %32
 %58 = phi i1 [ %36, %32 ], [ %53, %48 ], [ %53, %37 ], [ false, %41 ]
 %59 = phi i64 [ 0, %32 ], [ %56, %48 ], [ %56, %37 ], [ %43, %41 ]
 %60 = select i1 %35, i64 9223372036854775807, i64 -9223372036854775808
 %61 = icmp ule i64 %59, %60
 %62 = select i1 %58, i1 %61, i1 false
 br i1 %62, label %63, label %67

63: ; preds = %57
 store i8 1, ptr %0, align 8
 %64 = sub i64 0, %59
 %65 = select i1 %35, i64 %59, i64 %64
 %66 = getelementptr inbounds %struct.ResI, ptr %0, i64 0, i32 1
 store i64 %65, ptr %66, align 8
 br label %76

67: ; preds = %57
 store i8 0, ptr %0, align 8
 %68 = getelementptr inbounds %struct.ResI, ptr %0, i64 0, i32 1
 store i64 0, ptr %68, align 8
 %69 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %70 = add i64 %69, 25
 %71 = tail call ptr @malloc(i64 %70)
 store i8 39, ptr %71, align 1
 %72 = getelementptr inbounds i8, ptr %71, i64 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %72, ptr align 1 %1, i64 %69, i1 false)
 %73 = getelementptr inbounds i8, ptr %72, i64 %69
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(23) %73, ptr align 1 dereferenceable(23) @.str.5, i64 23, i1 false)
 %74 = getelementptr i8, ptr %71, i64 %69
 %75 = getelementptr i8, ptr %74, i64 24
 store i8 0, ptr %75, align 1
 br label %76

76: ; preds = %67, %63
 %77 = phi ptr [ %71, %67 ], [ null, %63 ]
 %78 = getelementptr inbounds %struct.ResI, ptr %0, i64 0, i32 2
 store ptr %77, ptr %78, align 8
 ret void
}

; Function Attrs: 
define void @nv_parse_float(ptr %0, ptr %1) {
 %3 = alloca ptr, align 8
 br label %4

4: ; preds = %10, %2
 %5 = phi ptr [ %1, %2 ], [ %13, %10 ]
 %6 = load i8, ptr %5, align 1
 switch i8 %6, label %7 [
 i8 32, label %10
 i8 12, label %10
 i8 11, label %10
 i8 10, label %10
 i8 9, label %10
 ]

7: ; preds = %4
 %8 = icmp eq i8 %6, 13
 %9 = zext i1 %8 to i32
 br label %10

10: ; preds = %4, %4, %4, %4, %4, %7
 %11 = phi i32 [ 1, %4 ], [ %9, %7 ], [ 1, %4 ], [ 1, %4 ], [ 1, %4 ], [ 1, %4 ]
 %12 = icmp eq i32 %11, 0
 %13 = getelementptr inbounds i8, ptr %5, i64 1
 br i1 %12, label %14, label %4

14: ; preds = %10
 %15 = tail call i64 @strlen(ptr dereferenceable(1) %5)
 %16 = tail call i64 @llvm.smin.i64(i64 %15, i64 0)
 br label %17

17: ; preds = %27, %14
 %18 = phi i64 [ %15, %14 ], [ %21, %27 ]
 %19 = icmp sgt i64 %18, 0
 br i1 %19, label %20, label %30

20: ; preds = %17
 %21 = add i64 %18, -1
 %22 = getelementptr inbounds i8, ptr %5, i64 %21
 %23 = load i8, ptr %22, align 1
 switch i8 %23, label %24 [
 i8 32, label %27
 i8 12, label %27
 i8 11, label %27
 i8 10, label %27
 i8 9, label %27
 ]

24: ; preds = %20
 %25 = icmp eq i8 %23, 13
 %26 = zext i1 %25 to i32
 br label %27

27: ; preds = %20, %20, %20, %20, %20, %24
 %28 = phi i32 [ 1, %20 ], [ %26, %24 ], [ 1, %20 ], [ 1, %20 ], [ 1, %20 ], [ 1, %20 ]
 %29 = icmp eq i32 %28, 0
 br i1 %29, label %30, label %17

30: ; preds = %17, %27
 %31 = phi i64 [ %16, %17 ], [ %18, %27 ]
 %32 = add i64 %31, 1
 %33 = tail call ptr @malloc(i64 %32)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %33, ptr align 1 %5, i64 %31, i1 false)
 %34 = getelementptr inbounds i8, ptr %33, i64 %31
 store i8 0, ptr %34, align 1
 %35 = icmp sgt i64 %31, 0
 br i1 %35, label %38, label %36

36: ; preds = %47, %30
 %37 = phi i1 [ %19, %30 ], [ %48, %47 ]
 br i1 %37, label %52, label %56

38: ; preds = %30, %47
 %39 = phi i64 [ %49, %47 ], [ 0, %30 ]
 %40 = getelementptr inbounds i8, ptr %33, i64 %39
 %41 = load i8, ptr %40, align 1
 %42 = freeze i8 %41
 %43 = add i8 %42, -48
 %44 = icmp ult i8 %43, 10
 br i1 %44, label %47, label %45

45: ; preds = %38
 switch i8 %42, label %46 [
 i8 121, label %47
 i8 116, label %47
 i8 110, label %47
 i8 105, label %47
 i8 102, label %47
 i8 101, label %47
 i8 97, label %47
 i8 84, label %47
 i8 78, label %47
 i8 73, label %47
 i8 70, label %47
 i8 69, label %47
 i8 65, label %47
 i8 46, label %47
 i8 45, label %47
 i8 43, label %47
 i8 89, label %47
 ]

46: ; preds = %45
 br label %47

47: ; preds = %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %45, %38, %46
 %48 = phi i1 [ false, %46 ], [ true, %45 ], [ true, %38 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ], [ true, %45 ]
 %49 = add i64 %39, 1
 %50 = icmp slt i64 %49, %31
 %51 = and i1 %48, %50
 br i1 %51, label %38, label %36

52: ; preds = %36
 call void @llvm.lifetime.start.p0(i64 8, ptr %3)
 store ptr null, ptr %3, align 8
 %53 = call double @strtod(ptr %33, ptr %3)
 %54 = load ptr, ptr %3, align 8
 %55 = icmp ne ptr %54, %34
 call void @llvm.lifetime.end.p0(i64 8, ptr %3)
 br label %56

56: ; preds = %52, %36
 %57 = phi i1 [ %55, %52 ], [ true, %36 ]
 %58 = phi double [ %53, %52 ], [ 0.000000e+00, %36 ]
 %59 = getelementptr inbounds %struct.ResF, ptr %0, i64 0, i32 1
 br i1 %57, label %61, label %60

60: ; preds = %56
 store i8 1, ptr %0, align 8
 store double %58, ptr %59, align 8
 br label %69

61: ; preds = %56
 store i8 0, ptr %0, align 8
 store double 0.000000e+00, ptr %59, align 8
 %62 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %63 = add i64 %62, 19
 %64 = tail call ptr @malloc(i64 %63)
 store i8 39, ptr %64, align 1
 %65 = getelementptr inbounds i8, ptr %64, i64 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %65, ptr align 1 %1, i64 %62, i1 false)
 %66 = getelementptr inbounds i8, ptr %65, i64 %62
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(17) %66, ptr align 1 dereferenceable(17) @.str.6, i64 17, i1 false)
 %67 = getelementptr i8, ptr %64, i64 %62
 %68 = getelementptr i8, ptr %67, i64 18
 store i8 0, ptr %68, align 1
 br label %69

69: ; preds = %61, %60
 %70 = phi ptr [ %64, %61 ], [ null, %60 ]
 %71 = getelementptr inbounds %struct.ResF, ptr %0, i64 0, i32 2
 store ptr %70, ptr %71, align 8
 ret void
}

; Function Attrs: 

; Function Attrs: memory(read, inaccessiblemem: none)
define i64 @nv_sum_i(ptr %0) {
 %2 = load i64, ptr %0, align 8
 %3 = icmp sgt i64 %2, 0
 br i1 %3, label %4, label %7

4: ; preds = %1
 %5 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 %6 = load ptr, ptr %5, align 8
 br label %9

7: ; preds = %9, %1
 %8 = phi i64 [ 0, %1 ], [ %14, %9 ]
 ret i64 %8

9: ; preds = %4, %9
 %10 = phi i64 [ 0, %4 ], [ %15, %9 ]
 %11 = phi i64 [ 0, %4 ], [ %14, %9 ]
 %12 = getelementptr inbounds i64, ptr %6, i64 %10
 %13 = load i64, ptr %12, align 8
 %14 = add i64 %13, %11
 %15 = add i64 %10, 1
 %16 = icmp eq i64 %15, %2
 br i1 %16, label %7, label %9
}

; Function Attrs: memory(read, inaccessiblemem: none)
define double @nv_sum_f(ptr %0) {
 %2 = load i64, ptr %0, align 8
 %3 = icmp sgt i64 %2, 0
 br i1 %3, label %4, label %7

4: ; preds = %1
 %5 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 %6 = load ptr, ptr %5, align 8
 br label %9

7: ; preds = %9, %1
 %8 = phi double [ 0.000000e+00, %1 ], [ %14, %9 ]
 ret double %8

9: ; preds = %4, %9
 %10 = phi i64 [ 0, %4 ], [ %15, %9 ]
 %11 = phi double [ 0.000000e+00, %4 ], [ %14, %9 ]
 %12 = getelementptr inbounds double, ptr %6, i64 %10
 %13 = load double, ptr %12, align 8
 %14 = fadd double %11, %13
 %15 = add i64 %10, 1
 %16 = icmp eq i64 %15, %2
 br i1 %16, label %7, label %9
}

; Function Attrs: 
define i64 @nv_pow_i(i64 %0, i64 %1) {
 %3 = icmp slt i64 %1, 0
 br i1 %3, label %4, label %5

4: ; preds = %2
 tail call void @__niv_crash(ptr @.str.7)
 br label %5

5: ; preds = %4, %2
 %6 = trunc i64 %1 to i32
 switch i32 %6, label %7 [
 i32 0, label %36
 i32 1, label %29
 ]

7: ; preds = %5
 %8 = and i64 %1, 4294967295
 br label %9

9: ; preds = %7, %27
 %10 = phi i64 [ %25, %27 ], [ %0, %7 ]
 %11 = phi i64 [ %21, %27 ], [ 1, %7 ]
 %12 = phi i64 [ %22, %27 ], [ %8, %7 ]
 %13 = and i64 %12, 1
 %14 = icmp eq i64 %13, 0
 br i1 %14, label %20, label %15

15: ; preds = %9
 %16 = tail call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %11, i64 %10)
 %17 = extractvalue { i64, i1 } %16, 1
 %18 = extractvalue { i64, i1 } %16, 0
 br i1 %17, label %19, label %20

19: ; preds = %15
 tail call void @__niv_crash(ptr @.str.8)
 br label %20

20: ; preds = %15, %19, %9
 %21 = phi i64 [ %18, %19 ], [ %18, %15 ], [ %11, %9 ]
 %22 = lshr i64 %12, 1
 %23 = tail call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %10, i64 %10)
 %24 = extractvalue { i64, i1 } %23, 1
 %25 = extractvalue { i64, i1 } %23, 0
 br i1 %24, label %26, label %27

26: ; preds = %20
 tail call void @__niv_crash(ptr @.str.8)
 br label %27

27: ; preds = %26, %20
 %28 = icmp ugt i64 %12, 3
 br i1 %28, label %9, label %29

29: ; preds = %27, %5
 %30 = phi i64 [ 1, %5 ], [ %21, %27 ]
 %31 = phi i64 [ %0, %5 ], [ %25, %27 ]
 %32 = tail call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %30, i64 %31)
 %33 = extractvalue { i64, i1 } %32, 1
 %34 = extractvalue { i64, i1 } %32, 0
 br i1 %33, label %35, label %36

35: ; preds = %29
 tail call void @__niv_crash(ptr @.str.8)
 br label %36

36: ; preds = %5, %29, %35
 %37 = phi i64 [ 1, %5 ], [ %34, %35 ], [ %34, %29 ]
 ret i64 %37
}

; Function Attrs: nocallback memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64)

; Function Attrs: memory(none)
define i32 @nv_chr_upper(i32 %0) {
 %2 = add i32 %0, -97
 %3 = icmp ult i32 %2, 26
 br i1 %3, label %4, label %6

4: ; preds = %1
 %5 = add i32 %0, -32
 br label %51

6: ; preds = %1
 %7 = icmp slt i32 %0, 128
 br i1 %7, label %51, label %8

8: ; preds = %6
 %9 = add i32 %0, -224
 %10 = icmp ult i32 %9, 31
 %11 = icmp ne i32 %0, 247
 %12 = and i1 %11, %10
 br i1 %12, label %13, label %15

13: ; preds = %8
 %14 = add i32 %0, -32
 br label %51

15: ; preds = %8
 %16 = icmp eq i32 %0, 255
 br i1 %16, label %51, label %17

17: ; preds = %15
 %18 = add i32 %0, -256
 %19 = icmp ult i32 %18, 56
 br i1 %19, label %20, label %22

20: ; preds = %17
 %21 = and i32 %0, 318
 br label %51

22: ; preds = %17
 %23 = add i32 %0, -313
 %24 = icmp ult i32 %23, 16
 br i1 %24, label %25, label %29

25: ; preds = %22
 %26 = and i32 %0, 1
 %27 = add i32 %0, -1
 %28 = add i32 %27, %26
 br label %51

29: ; preds = %22
 %30 = add i32 %0, -330
 %31 = icmp ult i32 %30, 46
 br i1 %31, label %32, label %34

32: ; preds = %29
 %33 = and i32 %0, 382
 br label %51

34: ; preds = %29
 %35 = add i32 %0, -945
 %36 = icmp ult i32 %35, 25
 %37 = icmp ne i32 %0, 962
 %38 = and i1 %37, %36
 br i1 %38, label %39, label %41

39: ; preds = %34
 %40 = add i32 %0, -32
 br label %51

41: ; preds = %34
 %42 = add i32 %0, -1072
 %43 = icmp ult i32 %42, 32
 br i1 %43, label %44, label %46

44: ; preds = %41
 %45 = add i32 %0, -32
 br label %51

46: ; preds = %41
 %47 = and i32 %0, 2147483632
 %48 = icmp eq i32 %47, 1104
 %49 = add i32 %0, -80
 %50 = select i1 %48, i32 %49, i32 %0
 br label %51

51: ; preds = %4, %6, %13, %15, %20, %25, %32, %39, %44, %46
 %52 = phi i32 [ %5, %4 ], [ %14, %13 ], [ %21, %20 ], [ %28, %25 ], [ %33, %32 ], [ %40, %39 ], [ %45, %44 ], [ %0, %6 ], [ 376, %15 ], [ %50, %46 ]
 ret i32 %52
}

; Function Attrs: memory(none)
define i32 @nv_chr_lower(i32 %0) {
 %2 = add i32 %0, -65
 %3 = icmp ult i32 %2, 26
 br i1 %3, label %4, label %6

4: ; preds = %1
 %5 = or disjoint i32 %0, 32
 br label %50

6: ; preds = %1
 %7 = icmp slt i32 %0, 128
 br i1 %7, label %50, label %8

8: ; preds = %6
 %9 = add i32 %0, -192
 %10 = icmp ult i32 %9, 31
 %11 = icmp ne i32 %0, 215
 %12 = and i1 %11, %10
 br i1 %12, label %13, label %15

13: ; preds = %8
 %14 = add i32 %0, 32
 br label %50

15: ; preds = %8
 %16 = icmp eq i32 %0, 376
 br i1 %16, label %50, label %17

17: ; preds = %15
 %18 = add i32 %0, -256
 %19 = icmp ult i32 %18, 56
 br i1 %19, label %20, label %22

20: ; preds = %17
 %21 = or i32 %0, 1
 br label %50

22: ; preds = %17
 %23 = add i32 %0, -313
 %24 = icmp ult i32 %23, 16
 br i1 %24, label %25, label %28

25: ; preds = %22
 %26 = and i32 %0, 1
 %27 = add i32 %26, %0
 br label %50

28: ; preds = %22
 %29 = add i32 %0, -330
 %30 = icmp ult i32 %29, 46
 br i1 %30, label %31, label %33

31: ; preds = %28
 %32 = or i32 %0, 1
 br label %50

33: ; preds = %28
 %34 = add i32 %0, -913
 %35 = icmp ult i32 %34, 25
 %36 = icmp ne i32 %0, 930
 %37 = and i1 %36, %35
 br i1 %37, label %38, label %40

38: ; preds = %33
 %39 = add i32 %0, 32
 br label %50

40: ; preds = %33
 %41 = add i32 %0, -1040
 %42 = icmp ult i32 %41, 32
 br i1 %42, label %43, label %45

43: ; preds = %40
 %44 = add i32 %0, 32
 br label %50

45: ; preds = %40
 %46 = and i32 %0, 2147483632
 %47 = icmp eq i32 %46, 1024
 %48 = or disjoint i32 %0, 80
 %49 = select i1 %47, i32 %48, i32 %0
 br label %50

50: ; preds = %4, %6, %13, %15, %20, %25, %31, %38, %43, %45
 %51 = phi i32 [ %5, %4 ], [ %14, %13 ], [ %21, %20 ], [ %27, %25 ], [ %32, %31 ], [ %39, %38 ], [ %44, %43 ], [ %0, %6 ], [ 255, %15 ], [ %49, %45 ]
 ret i32 %51
}

; Function Attrs: 
define i32 @nv_first_char(ptr %0) {
 %2 = load i8, ptr %0, align 1
 %3 = icmp eq i8 %2, 0
 br i1 %3, label %4, label %5

4: ; preds = %1
 tail call void @__niv_crash(ptr @.str.9)
 br label %5

5: ; preds = %4, %1
 %6 = load i8, ptr %0, align 1
 %7 = zext i8 %6 to i32
 %8 = icmp sgt i8 %6, -1
 br i1 %8, label %47, label %9

9: ; preds = %5
 %10 = icmp ult i8 %6, -32
 br i1 %10, label %11, label %19

11: ; preds = %9
 %12 = shl i32 %7, 6
 %13 = and i32 %12, 1984
 %14 = getelementptr inbounds i8, ptr %0, i64 1
 %15 = load i8, ptr %14, align 1
 %16 = and i8 %15, 63
 %17 = zext nneg i8 %16 to i32
 %18 = or disjoint i32 %13, %17
 br label %47

19: ; preds = %9
 %20 = icmp ult i8 %6, -16
 %21 = getelementptr inbounds i8, ptr %0, i64 1
 %22 = load i8, ptr %21, align 1
 %23 = and i8 %22, 63
 %24 = zext nneg i8 %23 to i32
 %25 = getelementptr inbounds i8, ptr %0, i64 2
 %26 = load i8, ptr %25, align 1
 %27 = and i8 %26, 63
 %28 = zext nneg i8 %27 to i32
 br i1 %20, label %29, label %35

29: ; preds = %19
 %30 = shl i32 %7, 12
 %31 = and i32 %30, 61440
 %32 = shl i32 %24, 6
 %33 = or disjoint i32 %32, %31
 %34 = or disjoint i32 %33, %28
 br label %47

35: ; preds = %19
 %36 = shl i32 %7, 18
 %37 = and i32 %36, 1835008
 %38 = shl i32 %24, 12
 %39 = or disjoint i32 %38, %37
 %40 = shl i32 %28, 6
 %41 = or disjoint i32 %39, %40
 %42 = getelementptr inbounds i8, ptr %0, i64 3
 %43 = load i8, ptr %42, align 1
 %44 = and i8 %43, 63
 %45 = zext nneg i8 %44 to i32
 %46 = or disjoint i32 %41, %45
 br label %47

47: ; preds = %5, %11, %29, %35
 %48 = phi i32 [ %18, %11 ], [ %34, %29 ], [ %46, %35 ], [ %7, %5 ]
 ret i32 %48
}

; Function Attrs: 
define i32 @nv_last_char(ptr %0) {
 %2 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %3 = icmp eq i64 %2, 0
 br i1 %3, label %4, label %5

4: ; preds = %1
 tail call void @__niv_crash(ptr @.str.10)
 br label %5

5: ; preds = %4, %1
 %6 = tail call i64 @llvm.smin.i64(i64 %2, i64 1)
 %7 = add i64 %6, -1
 br label %8

8: ; preds = %11, %5
 %9 = phi i64 [ %2, %5 ], [ %12, %11 ]
 %10 = icmp sgt i64 %9, 1
 br i1 %10, label %11, label %17

11: ; preds = %8
 %12 = add i64 %9, -1
 %13 = getelementptr inbounds i8, ptr %0, i64 %12
 %14 = load i8, ptr %13, align 1
 %15 = and i8 %14, -64
 %16 = icmp eq i8 %15, -128
 br i1 %16, label %8, label %17

17: ; preds = %8, %11
 %18 = phi i64 [ %6, %8 ], [ %9, %11 ]
 %19 = phi i64 [ %7, %8 ], [ %12, %11 ]
 %20 = getelementptr inbounds i8, ptr %0, i64 %19
 %21 = load i8, ptr %20, align 1
 %22 = zext i8 %21 to i32
 %23 = icmp sgt i8 %21, -1
 br i1 %23, label %62, label %24

24: ; preds = %17
 %25 = icmp ult i8 %21, -32
 br i1 %25, label %26, label %34

26: ; preds = %24
 %27 = shl i32 %22, 6
 %28 = and i32 %27, 1984
 %29 = getelementptr inbounds i8, ptr %0, i64 %18
 %30 = load i8, ptr %29, align 1
 %31 = and i8 %30, 63
 %32 = zext nneg i8 %31 to i32
 %33 = or disjoint i32 %28, %32
 br label %62

34: ; preds = %24
 %35 = icmp ult i8 %21, -16
 %36 = getelementptr inbounds i8, ptr %0, i64 %18
 %37 = load i8, ptr %36, align 1
 %38 = and i8 %37, 63
 %39 = zext nneg i8 %38 to i32
 %40 = getelementptr inbounds i8, ptr %20, i64 2
 %41 = load i8, ptr %40, align 1
 %42 = and i8 %41, 63
 %43 = zext nneg i8 %42 to i32
 br i1 %35, label %44, label %50

44: ; preds = %34
 %45 = shl i32 %22, 12
 %46 = and i32 %45, 61440
 %47 = shl i32 %39, 6
 %48 = or disjoint i32 %47, %46
 %49 = or disjoint i32 %48, %43
 br label %62

50: ; preds = %34
 %51 = shl i32 %22, 18
 %52 = and i32 %51, 1835008
 %53 = shl i32 %39, 12
 %54 = or disjoint i32 %53, %52
 %55 = shl i32 %43, 6
 %56 = or disjoint i32 %54, %55
 %57 = getelementptr inbounds i8, ptr %20, i64 3
 %58 = load i8, ptr %57, align 1
 %59 = and i8 %58, 63
 %60 = zext nneg i8 %59 to i32
 %61 = or disjoint i32 %56, %60
 br label %62

62: ; preds = %17, %26, %44, %50
 %63 = phi i32 [ %33, %26 ], [ %49, %44 ], [ %61, %50 ], [ %22, %17 ]
 ret i32 %63
}

; Function Attrs: 
define i64 @nv_minmax_i(ptr %0, i32 %1) {
 %3 = load i64, ptr %0, align 8
 %4 = icmp eq i64 %3, 0
 br i1 %4, label %5, label %8

5: ; preds = %2
 %6 = icmp eq i32 %1, 0
 %7 = select i1 %6, ptr @.str.12, ptr @.str.11
 tail call void @__niv_crash(ptr %7)
 br label %8

8: ; preds = %5, %2
 %9 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 %10 = load ptr, ptr %9, align 8
 %11 = load i64, ptr %10, align 8
 %12 = load i64, ptr %0, align 8
 %13 = icmp sgt i64 %12, 1
 br i1 %13, label %14, label %16

14: ; preds = %8
 %15 = icmp eq i32 %1, 0
 br label %18

16: ; preds = %30, %8
 %17 = phi i64 [ %11, %8 ], [ %31, %30 ]
 ret i64 %17

18: ; preds = %14, %30
 %19 = phi i64 [ 1, %14 ], [ %32, %30 ]
 %20 = phi i64 [ %11, %14 ], [ %31, %30 ]
 %21 = getelementptr inbounds i64, ptr %10, i64 %19
 %22 = load i64, ptr %21, align 8
 br i1 %15, label %25, label %23

23: ; preds = %18
 %24 = icmp sgt i64 %22, %20
 br i1 %24, label %27, label %30

25: ; preds = %18
 %26 = icmp slt i64 %22, %20
 br i1 %26, label %27, label %30

27: ; preds = %25, %23
 %28 = getelementptr inbounds i64, ptr %10, i64 %19
 %29 = load i64, ptr %28, align 8
 br label %30

30: ; preds = %23, %25, %27
 %31 = phi i64 [ %29, %27 ], [ %20, %23 ], [ %20, %25 ]
 %32 = add i64 %19, 1
 %33 = icmp eq i64 %32, %12
 br i1 %33, label %16, label %18
}

; Function Attrs: 
define double @nv_minmax_f(ptr %0, i32 %1) {
 %3 = load i64, ptr %0, align 8
 %4 = icmp eq i64 %3, 0
 br i1 %4, label %5, label %8

5: ; preds = %2
 %6 = icmp eq i32 %1, 0
 %7 = select i1 %6, ptr @.str.12, ptr @.str.11
 tail call void @__niv_crash(ptr %7)
 br label %8

8: ; preds = %5, %2
 %9 = getelementptr inbounds %struct.List, ptr %0, i64 0, i32 2
 %10 = load ptr, ptr %9, align 8
 %11 = load double, ptr %10, align 8
 %12 = load i64, ptr %0, align 8
 %13 = icmp sgt i64 %12, 1
 br i1 %13, label %14, label %16

14: ; preds = %8
 %15 = icmp eq i32 %1, 0
 br label %18

16: ; preds = %30, %8
 %17 = phi double [ %11, %8 ], [ %31, %30 ]
 ret double %17

18: ; preds = %14, %30
 %19 = phi i64 [ 1, %14 ], [ %32, %30 ]
 %20 = phi double [ %11, %14 ], [ %31, %30 ]
 %21 = getelementptr inbounds double, ptr %10, i64 %19
 %22 = load double, ptr %21, align 8
 br i1 %15, label %25, label %23

23: ; preds = %18
 %24 = fcmp ogt double %22, %20
 br i1 %24, label %27, label %30

25: ; preds = %18
 %26 = fcmp olt double %22, %20
 br i1 %26, label %27, label %30

27: ; preds = %25, %23
 %28 = getelementptr inbounds double, ptr %10, i64 %19
 %29 = load double, ptr %28, align 8
 br label %30

30: ; preds = %23, %25, %27
 %31 = phi double [ %29, %27 ], [ %20, %23 ], [ %20, %25 ]
 %32 = add i64 %19, 1
 %33 = icmp eq i64 %32, %12
 br i1 %33, label %16, label %18
}

; Function Attrs: allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: nocallback memory(none)
declare i64 @llvm.smax.i64(i64, i64)

; Function Attrs: nocallback memory(none)
declare i64 @llvm.abs.i64(i64, i1 )

; Function Attrs: nocallback memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr , i8, i64, i1 )

; Function Attrs: nocallback memory(none)
declare i64 @llvm.smin.i64(i64, i64)





; ---- random numbers (xorshift64, seeded from the clock the first time)
@nv.seed = global i64 0
declare i64 @time(ptr)
define i64 @nv_rand() {
entry:
  %s = load i64, ptr @nv.seed
  %z = icmp eq i64 %s, 0
  br i1 %z, label %init, label %go
init:
  %t = call i64 @time(ptr null)
  %t2 = mul i64 %t, 6364136223846793005
  %t3 = or i64 %t2, 1
  br label %go
go:
  %x0 = phi i64 [%s, %entry], [%t3, %init]
  %a = shl i64 %x0, 13
  %x1 = xor i64 %x0, %a
  %b = lshr i64 %x1, 7
  %x2 = xor i64 %x1, %b
  %c = shl i64 %x2, 17
  %x3 = xor i64 %x2, %c
  store i64 %x3, ptr @nv.seed
  ret i64 %x3
}

; ---- files: folders, sizes, copy, delete, lines (Go 44)
declare ptr @fopen(ptr, ptr)
declare i32 @fclose(ptr)
declare i32 @fseek(ptr, i64, i32)
declare i64 @ftell(ptr)
declare i64 @fread(ptr, i64, i64, ptr)
declare i64 @fwrite(ptr, i64, i64, ptr)
declare i32 @access(ptr, i32)
declare ptr @getenv(ptr)
declare i32 @mkdir(ptr, i32)
declare i32 @rename(ptr, ptr)
declare ptr @opendir(ptr)
declare ptr @readdir(ptr)
declare i32 @closedir(ptr)
declare i32 @nftw(ptr, ptr, i32, i32)
declare i32 @remove(ptr)
declare i32 @uname(ptr)
declare ptr @strdup(ptr)
@nv.rbs = private constant [3 x i8] c"rb\00"
@nv.wbs = private constant [3 x i8] c"wb\00"

define void @nv_lines(ptr %lp, ptr %s) {
entry:
  %tmp = alloca ptr
  store %List zeroinitializer, ptr %lp
  br label %loop
loop:
  %st = phi ptr [%s, %entry], [%nx, %pushed]
  %q = call ptr @strchr(ptr %st, i32 10)
  %none = icmp eq ptr %q, null
  br i1 %none, label %last, label %mid
last:
  %c0 = load i8, ptr %st
  %e = icmp eq i8 %c0, 0
  br i1 %e, label %done, label %lastpush
lastpush:
  %d = call ptr @strdup(ptr %st)
  store ptr %d, ptr %tmp
  call void @__niv_push(ptr %lp, ptr %tmp, i64 8)
  br label %done
mid:
  %a = ptrtoint ptr %q to i64
  %b = ptrtoint ptr %st to i64
  %n = sub i64 %a, %b
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %chk, label %mk
chk:
  %n1 = sub i64 %n, 1
  %pp = getelementptr i8, ptr %st, i64 %n1
  %pc = load i8, ptr %pp
  %cr = icmp eq i8 %pc, 13
  %n2 = select i1 %cr, i64 %n1, i64 %n
  br label %mk
mk:
  %m = phi i64 [%n, %mid], [%n2, %chk]
  %m1 = add i64 %m, 1
  %buf = call ptr @malloc(i64 %m1)
  call ptr @memcpy(ptr %buf, ptr %st, i64 %m)
  %ep = getelementptr i8, ptr %buf, i64 %m
  store i8 0, ptr %ep
  store ptr %buf, ptr %tmp
  call void @__niv_push(ptr %lp, ptr %tmp, i64 8)
  %nx = getelementptr i8, ptr %q, i64 1
  br label %pushed
pushed:
  br label %loop
done:
  ret void
}

define i64 @nv_fsize(ptr %p) {
entry:
  %f = call ptr @fopen(ptr %p, ptr @nv.rbs)
  %bad = icmp eq ptr %f, null
  br i1 %bad, label %fail, label %ok
fail:
  ret i64 -1
ok:
  call i32 @fseek(ptr %f, i64 0, i32 2)
  %n = call i64 @ftell(ptr %f)
  call i32 @fclose(ptr %f)
  ret i64 %n
}

define i32 @nv_copy(ptr %a, ptr %b) {
entry:
  %fa = call ptr @fopen(ptr %a, ptr @nv.rbs)
  %na = icmp eq ptr %fa, null
  br i1 %na, label %e1, label %o2
e1:
  ret i32 1
o2:
  %fb = call ptr @fopen(ptr %b, ptr @nv.wbs)
  %nb = icmp eq ptr %fb, null
  br i1 %nb, label %e2, label %lp
e2:
  call i32 @fclose(ptr %fa)
  ret i32 1
lp:
  %buf = alloca [4096 x i8]
  br label %l
l:
  %n = call i64 @fread(ptr %buf, i64 1, i64 4096, ptr %fa)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %dn, label %w
w:
  call i64 @fwrite(ptr %buf, i64 1, i64 %n, ptr %fb)
  br label %l
dn:
  call i32 @fclose(ptr %fa)
  call i32 @fclose(ptr %fb)
  ret i32 0
}

; ---- one line from the keyboard (null when nothing is left to read)
declare i32 @getchar()
define ptr @nv_readline() {
entry:
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  br label %loop
loop:
  %n = phi i64 [0, %entry], [%n2, %put]
  %c = call i32 @getchar()
  %eof = icmp slt i32 %c, 0
  br i1 %eof, label %end, label %chk
chk:
  %nl = icmp eq i32 %c, 10
  br i1 %nl, label %done, label %put
put:
  %b = trunc i32 %c to i8
  call void @__niv_sb_putc(ptr %sb, i8 %b)
  %n2 = add i64 %n, 1
  br label %loop
end:
  %z = icmp eq i64 %n, 0
  br i1 %z, label %none, label %done
none:
  ret ptr null
done:
  %s = load ptr, ptr %sb
  ret ptr %s
}

; ---- everything left on the keyboard input, as one String
define ptr @nv_readall() {
entry:
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  br label %loop
loop:
  %c = call i32 @getchar()
  %eof = icmp slt i32 %c, 0
  br i1 %eof, label %done, label %put
put:
  %b = trunc i32 %c to i8
  call void @__niv_sb_putc(ptr %sb, i8 %b)
  br label %loop
done:
  %s = load ptr, ptr %sb
  ret ptr %s
}

; ---- sized numbers (Go 46)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64)
declare { i128, i1 } @llvm.sadd.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.ssub.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.smul.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.uadd.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.usub.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.umul.with.overflow.i128(i128, i128)

define ptr @__niv_u128_dec(i128 %x, i1 %neg) {
entry:
  %buf = call ptr @malloc(i64 48)
  %end = getelementptr i8, ptr %buf, i64 47
  store i8 0, ptr %end
  br label %loop
loop:
  %v = phi i128 [%x, %entry], [%q, %loop]
  %p = phi ptr [%end, %entry], [%p1, %loop]
  %r = urem i128 %v, 10
  %q = udiv i128 %v, 10
  %d = trunc i128 %r to i8
  %c = add i8 %d, 48
  %p1 = getelementptr i8, ptr %p, i64 -1
  store i8 %c, ptr %p1
  %more = icmp ne i128 %q, 0
  br i1 %more, label %loop, label %fin
fin:
  br i1 %neg, label %sign, label %done
sign:
  %p2 = getelementptr i8, ptr %p1, i64 -1
  store i8 45, ptr %p2
  br label %done
done:
  %res = phi ptr [%p1, %fin], [%p2, %sign]
  ret ptr %res
}

define ptr @__niv_u128_str(i128 %x) {
  %s = call ptr @__niv_u128_dec(i128 %x, i1 false)
  ret ptr %s
}

define ptr @__niv_i128_str(i128 %x) {
  %neg = icmp slt i128 %x, 0
  %n = sub i128 0, %x
  %u = select i1 %neg, i128 %n, i128 %x
  %s = call ptr @__niv_u128_dec(i128 %u, i1 %neg)
  ret ptr %s
}

define ptr @__niv_f32_str(double %x) {
entry:
  %buf = alloca [64 x i8]
  %fin = fcmp ord double %x, %x
  %ax = call double @llvm.fabs.f64(double %x)
  %notinf = fcmp olt double %ax, 0x7FF0000000000000
  %ok = and i1 %fin, %notinf
  br i1 %ok, label %go, label %plain
plain:
  %s0 = call ptr @__niv_f64_str(double %x)
  ret ptr %s0
go:
  %xf = fptrunc double %x to float
  br label %loop
loop:
  %p = phi i32 [0, %go], [%p1, %next]
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.fmt_e, i32 %p, double %x)
  %d = call double @strtod(ptr %buf, ptr null)
  %df = fptrunc double %d to float
  %same = fcmp oeq float %df, %xf
  %last = icmp sge i32 %p, 8
  %stop = or i1 %same, %last
  br i1 %stop, label %fin2, label %next
next:
  %p1 = add i32 %p, 1
  br label %loop
fin2:
  %s = call ptr @__niv_f64_str(double %d)
  ret ptr %s
}
; --- portable stdin/stdout (macOS has no @stdin/@stdout symbols) ---
@nv_fdmode_r = private unnamed_addr constant [2 x i8] c"r\00"
@nv_fdmode_w = private unnamed_addr constant [2 x i8] c"w\00"
@nv_fd_in = internal global ptr null
@nv_fd_out = internal global ptr null
declare ptr @fdopen(i32, ptr)
define ptr @nv_get_in() {
  %1 = load ptr, ptr @nv_fd_in
  %2 = icmp eq ptr %1, null
  br i1 %2, label %mk, label %ok
mk:
  %3 = call ptr @fdopen(i32 0, ptr @nv_fdmode_r)
  store ptr %3, ptr @nv_fd_in
  ret ptr %3
ok:
  ret ptr %1
}
define ptr @nv_get_out() {
  %1 = load ptr, ptr @nv_fd_out
  %2 = icmp eq ptr %1, null
  br i1 %2, label %mk, label %ok
mk:
  %3 = call ptr @fdopen(i32 1, ptr @nv_fdmode_w)
  store ptr %3, ptr @nv_fd_out
  ret ptr %3
ok:
  ret ptr %1
}

; ---- nvnet, nvthr, nvproc, nvgc, nvfs = the C part of the runtime (runtime/*.c). It is NOT LLVM text any more: tools/build_rt.sh compiles it with the clang of the machine into nvrt.a, linked with every program; only the declarations are here.
; (nivc cuts runtime.ll at the line above: before it malloc/free become the collecting memory, after it everything stays as written. Keep that first word exactly: "; ---- nvnet".)
declare ptr @nv_net_err()
; ---- nvwin (runtime_os/nvwin_core.c: the OS layer of the windows, linked only into programs with  window { }  by nivc; numbers are times 100)
declare i64 @nv_win_new()
declare i64 @nv_win_title(i64, ptr)
declare i64 @nv_win_titlebar(i64, i64)
declare i64 @nv_win_size(i64, i64, i64)
declare i64 @nv_win_min_size(i64, i64, i64)
declare i64 @nv_win_max_size(i64, i64, i64)
declare i64 @nv_win_buttons(i64, i64, i64)
declare i64 @nv_win_buttons_off(i64)
declare i64 @nv_win_button_off(i64, i64)
declare i64 @nv_win_opacity(i64, i64)
declare i64 @nv_win_blur(i64, i64)
declare i64 @nv_win_theme(i64, ptr)
declare i64 @nv_win_radius(i64, i64, i64, i64, i64)
declare i64 @nv_win_border(i64, i64)
declare i64 @nv_win_border_off(i64)
declare i64 @nv_win_border_color(i64, ptr)
declare i64 @nv_win_keep_running(i64, i64)
declare i64 @nv_win_drag(i64, i64, i64, i64, i64, i64)
declare i64 @nv_win_remember(i64, i64)
declare i64 @nv_win_appicon(i64, ptr, ptr)
declare i64 @nv_win_run(i64)
declare i64 @nv_pnl_new(i64, i64)
declare i64 @nv_pnl_fixed(i64, i64)
declare i64 @nv_pnl_range(i64, i64, i64)
declare i64 @nv_pnl_frame(i64, i64)
declare i64 @nv_pnl_open(i64, i64)
declare i64 @nv_pnl_visible(i64, i64)
declare i64 @nv_pnl_parent(i64, i64)
declare i64 @nv_pnl_opacity(i64, i64)
declare i64 @nv_pnl_free(i64, i64)
declare i64 @nv_pnl_color(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare i64 @nv_pnl_stroke_color(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare i64 @nv_pnl_stroke(i64, i64, i64)
declare i64 @nv_pnl_radius(i64, i64, i64)
declare i64 @nv_pnl_padding(i64, i64, i64)
declare i64 @nv_pnl_is_dark()
declare i64 @nv_win_frame(i64)
declare i64 @nv_win_named(ptr)
declare i64 @nv_win_flag(i64, i64, i64)
declare i64 @nv_win_child_of(i64, ptr)
declare i64 @nv_win_open(ptr)
declare i64 @nv_win_close(ptr)
declare i64 @nv_win_close_this()
declare i64 @nv_win_is_open(ptr)
declare i64 @nv_win_count(ptr)
declare i64 @nv_win_focus(ptr)
declare i64 @nv_win_number()
declare i64 @nv_win_next(i64)
declare i64 @nv_win_enter(i64)
declare i64 @nv_mac_menu_item(ptr, ptr, ptr, i64, i64, i64)
declare i64 @nv_mac_menu_enable(ptr, ptr, i64)
declare i64 @nv_mac_menu_tick(ptr, ptr, i64)
declare i64 @nv_mac_menu_remove(ptr, ptr)
declare i64 @nv_mac_menu_count()
declare ptr @nv_mac_recent_menu(ptr)
declare i64 @nv_mac_dock_item(ptr, i64, i64)
declare i64 @nv_mac_dock_remove(ptr)
declare i64 @nv_mac_dock_option(i64, i64)
declare i64 @nv_mac_recent_add(ptr)
declare i64 @nv_mac_recent_remove(ptr)
declare i64 @nv_mac_recent_clear()
declare i64 @nv_mac_recent_count()
declare ptr @nv_mac_recent_list()
declare ptr @nv_mac_open_panel(ptr, ptr, i64)
declare ptr @nv_mac_save_panel(ptr, ptr, ptr)
declare ptr @nv_mac_dropped_files()
declare ptr @nv_mac_dropped_text()
declare i64 @nv_mac_drop_count()
declare i64 @nv_mac_drag_out(ptr)
declare i64 @nv_mac_fullscreen(i64)
declare i64 @nv_mac_is_fullscreen()
declare i64 @nv_mac_cursor(ptr)
declare i64 @nv_mac_share_text(ptr)
declare i64 @nv_mac_share_file(ptr)
declare i64 @nv_mac_quick_look(ptr)
declare i64 @nv_mac_toast(ptr, i64)
declare i64 @nv_mac_notify(ptr, ptr)
declare i64 @nv_mac_doc_new()
declare i64 @nv_mac_doc_open(ptr)
declare i64 @nv_mac_doc_set_text(ptr)
declare ptr @nv_mac_doc_text()
declare ptr @nv_mac_doc_path()
declare ptr @nv_mac_doc_title()
declare i64 @nv_mac_doc_edited()
declare i64 @nv_mac_doc_has_path()
declare i64 @nv_mac_doc_save()
declare i64 @nv_mac_doc_save_as(ptr)
declare i64 @nv_mac_doc_autosave(i64)
declare i64 @nv_pnl_begin(i64)
declare i64 @nv_btn_new()
declare i64 @nv_lay_new()
declare i64 @nv_lay_num(i64, i64, i64)
declare i64 @nv_lay_col(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare i64 @nv_lay_begin(i64)
declare i64 @nv_lay_end()
declare i64 @nv_scr_hold_here(ptr)
declare i64 @nv_scr_new()
declare i64 @nv_scr_hold(i64, ptr)
declare i64 @nv_lst_open(ptr, i64)
declare i64 @nv_lst_cur()
declare i64 @nv_lst_cfg(i64, i64, i64)
declare i64 @nv_lst_text(i64, i64, ptr, i64, i64, i64)
declare i64 @nv_lst_next(i64)
declare i64 @nv_lst_gap_above(i64, i64)
declare i64 @nv_lst_gap_below(i64)
declare i64 @nv_lst_depth(i64)
declare i64 @nv_lst_content(i64)
declare i64 @nv_lst_count(i64)
declare i64 @nv_lst_rowpx(i64)
declare i64 @nv_lst_info(i64, i64)
declare i64 @nv_lst_is_sel(i64, i64)
declare i64 @nv_lst_clicked(i64, i64, i64)
declare i64 @nv_lst_rclicked(i64, i64)
declare i64 @nv_lst_renaming(i64, i64, ptr)
declare i64 @nv_lst_rename_text(i64, ptr)
declare i64 @nv_lst_rename_end(i64, i64)
declare ptr @nv_lst_str(i64, i64)
declare ptr @nv_lst_menu_text(i64, i64)
declare ptr @nv_lst_col_text(i64, i64)
declare i64 @nv_lst_menu_state(i64, i64)
declare i64 @nv_lst_menu_pick(i64, i64)
declare i64 @nv_fold_path(i64, ptr)
declare i64 @nv_fold_get(i64, i64)
declare i64 @nv_fold_set(i64, i64)
declare i64 @nv_fold_enter(i64, i64)
declare i64 @nv_fold_leave(i64)
declare i64 @nv_lst_gridopen(i64, i64)
declare i64 @nv_lst_esc()
declare i64 @nv_tbl_align(i64, i64)
declare i64 @nv_tbl_colw(i64, i64)
declare i64 @nv_tbl_head_click(i64, i64)
declare i64 @nv_tbl_set_sort(i64, i64, i64)
declare i64 @nv_tbl_resize(i64, i64, i64)
declare i64 @nv_lst_drag_step(i64, i64, i64)
declare i64 @nv_lst_dragging(i64)
declare i64 @nv_lst_drag_to(i64)
declare i64 @nv_lst_close(i64)
declare i64 @nv_lst_ask(ptr, i64, i64)
declare i64 @nv_lst_select(ptr, i64, i64)
declare i64 @nv_lst_select_none(ptr)
declare ptr @nv_lst_ask_str(ptr, i64)
declare i64 @nv_scr_flag(i64, i64, i64)
declare i64 @nv_scr_cover(i64, ptr)
declare i64 @nv_scr_begin(i64)
declare i64 @nv_scr_end()
declare i64 @nv_ui_space(i64)
declare i64 @nv_btn_num(i64, i64, i64, i64)
declare i64 @nv_btn_col(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare i64 @nv_btn_str(i64, i64, ptr)
declare i64 @nv_btn_clicked(i64)
declare i64 @nv_btn_hovered(i64)
declare i64 @nv_txt_cfg(i64)
declare i64 @nv_txt_put(i64, ptr)
declare i64 @nv_txt_pending(i64)
declare ptr @nv_txt_text(i64)
declare i64 @nv_txt_entered(i64)
declare i64 @nv_txt_focused(i64)
declare i64 @nv_txt_note(i64, i64, i64)
declare i64 @nv_term_cfg_str(i64, i64, ptr)
declare i64 @nv_term_cfg_num(i64, i64, i64)
declare i64 @nv_term_cfg(i64)
declare i64 @nv_term_info(i64, i64)
declare ptr @nv_term_title(i64)
declare i64 @nv_term_do(ptr, i64, ptr)
declare ptr @nv_term_text(ptr, i64)
declare i64 @nv_pty_open(ptr, ptr, i64, i64, i64)
declare i64 @nv_pty_read_out(i64)
declare i64 @nv_pty_write(i64, ptr)
declare i64 @nv_pty_resize(i64, i64, i64)
declare i64 @nv_pty_alive(i64)
declare i64 @nv_pty_exit_code(i64)
declare i64 @nv_pty_kill(i64, i64)
declare i64 @nv_pty_wait(i64, i64)
declare i64 @nv_pty_close(i64)
declare i64 @nv_pty_pid(i64)
declare i64 @nv_pty_why_out(i64)
declare i64 @nv_txt_cmd(i64, i64, i64, i64)
declare i64 @nv_txt_cmds(i64, i64, ptr)
declare ptr @nv_txt_get(i64, i64)
declare i64 @nv_txt_slot_of(ptr)
declare i64 @nv_key_event(i64, i64, i64, i64, i64)
declare i64 @nv_key_down(i64)
declare i64 @nv_key_mods(i64)
declare ptr @nv_key_typed(i64)
declare i64 @nv_mouse_pos(i64)
declare i64 @nv_mouse_delta(i64)
declare i64 @nv_mouse_scroll(i64)
declare i64 @nv_mouse_down(i64)
declare i64 @nv_btn_event(i64, i64)
declare i64 @nv_pnl_event(i64)
declare i64 @nv_net_connect_hp(ptr, i64, ptr)
declare i64 @nv_net_connect(ptr)
declare i64 @nv_net_send_all(i64, ptr, ptr)
declare ptr @nv_net_read_all(i64, ptr)
declare void @nv_net_shutdown_write(i64)
declare void @nv_net_close(i64)
declare ptr @nv_net_read_text(i64)
declare i64 @nv_net_listen(i64)
declare i64 @nv_net_accept(i64)
declare ptr @nv_net_read_some(i64)
declare void @nv_net_reply(i64, ptr)
declare i64 @nv_http_do(ptr, ptr, ptr, ptr, ptr)
declare i64 @nv_http_code()
declare ptr @nv_http_loc()
declare ptr @nv_http_stat()
declare ptr @nv_http_body()
declare i64 @nv_curl(ptr, ptr, ptr)
declare i64 @nv_http_do_f(ptr, ptr, ptr, ptr, ptr, i64)
declare i64 @nv_curl_f(ptr, ptr, ptr, i64)
declare void @nv_thread_crash(ptr)
declare ptr @nv_task_start(ptr, ptr)
declare i64 @nv_task_wait(ptr)
declare ptr @nv_task_res(ptr)
declare ptr @nv_task_msg(ptr)
declare i64 @nv_task_is_done(ptr)
declare i64 @nv_cpus()
declare ptr @nv_chan_new()
declare i64 @nv_chan_send(ptr, ptr)
declare ptr @nv_chan_recv(ptr, i64, double)
declare void @nv_chan_close(ptr)
declare i64 @nv_chan_len(ptr)
declare ptr @nv_shared_new(ptr)
declare ptr @nv_shared_lock(ptr)
declare void @nv_shared_unlock(ptr)
declare ptr @nv_proc_out()
declare ptr @nv_proc_err()
declare ptr @nv_proc_why()
declare i64 @nv_proc_id()
declare i64 @nv_cz_pack(ptr)
declare i64 @nv_cz_unpack(ptr)
declare i64 @nv_cr_seal(ptr, ptr)
declare i64 @nv_cr_open(ptr, ptr)
declare i64 @nv_cr_hmac(ptr, ptr)
declare i64 @nv_cr_random(i64)
declare i64 @nv_proc_run(ptr, ptr)
declare i64 @nv_proc_show(ptr, ptr)
declare i64 @nv_tty_ok()
declare i64 @nv_tty_raw(i64)
declare i64 @nv_tty_event(i64)
declare i64 @nv_tty_ask_pos()
declare i64 @nv_tty_cols()
declare i64 @nv_tty_rows()
declare i64 @nv_now_ms()
declare i64 @nv_bg_start(ptr, ptr, ptr)
declare i64 @nv_bg_poll(i64)
declare i64 @nv_bg_kill(i64)
declare i64 @nv_sleep_ms(i64)
declare i64 @nv_lsp_read()
declare i64 @nv_out_text(ptr)
declare i64 @nv_diag_on(i64 returned)
declare i64 @nv_diag_is()
declare i64 @nv_diag_add(ptr)
declare i64 @nv_diag_take()
declare i64 @nv_over_set(ptr, ptr)
declare i64 @nv_over_is(ptr)
declare i64 @nv_over_load()
declare ptr @nv_slice(ptr, i64, i64)
declare void @nv_gc_park_begin()
declare void @nv_gc_park_end()
declare void @nv_gc_thread_begin(ptr)
declare void @nv_gc_thread_end()
declare void @nv_gc_init(ptr)
declare void @nv_gc_mt_on()
declare void @nv_gc_disable()
declare ptr @nv_gc_malloc(i64)
declare ptr @nv_gc_calloc(i64, i64)
declare ptr @nv_gc_realloc(ptr, i64)
declare void @nv_gc_free(ptr)
declare i32 @nv_dir_names(ptr, ptr)
declare i32 @nv_isdir(ptr)
declare i32 @nv_mkdirs(ptr)
declare i32 @nv_rmtree(ptr)
declare i64 @nv_mac_alert(ptr, ptr, ptr, i64)
declare i64 @nv_scr_to(i64, i64)
declare i64 @nv_scr_goto(i64, i64)
declare i64 @nv_scr_goto_widget(i64, i64, i64)
declare i64 @nv_scr_get(i64, i64)
declare i64 @nv_cn_box(i64, i64)
declare i64 @nv_cn_set(i64, i64)
declare i64 @nv_cn_get(i64)
