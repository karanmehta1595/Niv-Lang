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
  %buf = call ptr @nv_gc_malloc(i64 24)
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 24, ptr @.fmt_d, i64 %x)
  ret ptr %buf
}

define ptr @__niv_cat(ptr %a, ptr %b) {
  %la = call i64 @strlen(ptr %a)
  %lb = call i64 @strlen(ptr %b)
  %n = add i64 %la, %lb
  %n1 = add i64 %n, 1
  %buf = call ptr @nv_gc_malloc(i64 %n1)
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
  %buf = call ptr @nv_gc_malloc(i64 400)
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
  %buf = call ptr @nv_gc_malloc(i64 %sz)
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
  %nd = call ptr @nv_gc_realloc(ptr %old, i64 %bytes)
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
  %buf = call ptr @nv_gc_malloc(i64 %bs)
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
  %nd = call ptr @nv_gc_realloc(ptr %old, i64 %bytes)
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
  %b = call ptr @nv_gc_malloc(i64 64)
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
  %nb = call ptr @nv_gc_realloc(ptr %buf, i64 %nc)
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
 %52 = tail call ptr @nv_gc_malloc(i64 %51)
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
 %73 = tail call ptr @nv_gc_malloc(i64 %72)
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
 %5 = tail call ptr @nv_gc_malloc(i64 %4)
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
 %5 = tail call ptr @nv_gc_malloc(i64 %4)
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
 %45 = tail call ptr @nv_gc_malloc(i64 %44)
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
 %45 = tail call ptr @nv_gc_malloc(i64 %44)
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
 %56 = tail call ptr @nv_gc_realloc(ptr %54, i64 %55)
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
 %24 = tail call ptr @nv_gc_malloc(i64 %23)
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
 %35 = tail call ptr @nv_gc_realloc(ptr %33, i64 %34)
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
 %52 = tail call ptr @nv_gc_malloc(i64 %51)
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
 %63 = tail call ptr @nv_gc_realloc(ptr %61, i64 %62)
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
 %76 = tail call ptr @nv_gc_malloc(i64 %75)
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
 %87 = tail call ptr @nv_gc_realloc(ptr %85, i64 %86)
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
 %63 = tail call ptr @nv_gc_realloc(ptr %61, i64 %62)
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
 %24 = tail call ptr @nv_gc_malloc(i64 %23)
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
 %7 = tail call ptr @nv_gc_malloc(i64 %6)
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
 %4 = tail call ptr @nv_gc_malloc(i64 %3)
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
define ptr @nv_slice(ptr %0, i64 %1, i64 %2) {
 %4 = alloca [3 x i64], align 16
 %5 = alloca [24 x i8], align 16
 %6 = load i8, ptr %0, align 1
 %7 = icmp eq i8 %6, 0
 br i1 %7, label %19, label %8

8: ; preds = %3, %8
 %9 = phi i8 [ %17, %8 ], [ %6, %3 ]
 %10 = phi i64 [ %15, %8 ], [ 0, %3 ]
 %11 = phi ptr [ %16, %8 ], [ %0, %3 ]
 %12 = and i8 %9, -64
 %13 = icmp ne i8 %12, -128
 %14 = zext i1 %13 to i64
 %15 = add i64 %10, %14
 %16 = getelementptr inbounds i8, ptr %11, i64 1
 %17 = load i8, ptr %16, align 1
 %18 = icmp eq i8 %17, 0
 br i1 %18, label %19, label %8

19: ; preds = %8, %3
 %20 = phi i64 [ 0, %3 ], [ %15, %8 ]
 %21 = icmp slt i64 %1, 0
 %22 = icmp slt i64 %2, %1
 %23 = or i1 %21, %22
 %24 = icmp slt i64 %20, %2
 %25 = select i1 %23, i1 true, i1 %24
 br i1 %25, label %26, label %102

26: ; preds = %19
 %27 = tail call dereferenceable_or_null(200) ptr @nv_gc_malloc(i64 200)
 br label %28

28: ; preds = %26, %28
 %29 = phi i8 [ 115, %26 ], [ %35, %28 ]
 %30 = phi ptr [ %27, %26 ], [ %32, %28 ]
 %31 = phi i64 [ 0, %26 ], [ %33, %28 ]
 %32 = getelementptr inbounds i8, ptr %30, i64 1
 store i8 %29, ptr %30, align 1
 %33 = add i64 %31, 1
 %34 = getelementptr inbounds i8, ptr @.str, i64 %33
 %35 = load i8, ptr %34, align 1
 %36 = icmp eq i64 %33, 9
 br i1 %36, label %37, label %28

37: ; preds = %28
 call void @llvm.lifetime.start.p0(i64 24, ptr %4)
 store i64 %1, ptr %4, align 16
 %38 = getelementptr inbounds i64, ptr %4, i64 1
 store i64 %2, ptr %38, align 8
 %39 = getelementptr inbounds i64, ptr %4, i64 2
 store i64 %20, ptr %39, align 16
 br label %41

40: ; preds = %90
 store i8 0, ptr %91, align 1
 tail call void @__niv_crash(ptr %27)
 call void @llvm.lifetime.end.p0(i64 24, ptr %4)
 br label %102

41: ; preds = %37, %90
 %42 = phi i64 [ 0, %37 ], [ %92, %90 ]
 %43 = phi ptr [ %32, %37 ], [ %91, %90 ]
 %44 = getelementptr inbounds [3 x i64], ptr %4, i64 0, i64 %42
 %45 = load i64, ptr %44, align 8
 call void @llvm.lifetime.start.p0(i64 24, ptr %5)
 %46 = icmp slt i64 %45, 0
 %47 = tail call i64 @llvm.abs.i64(i64 %45, i1 true)
 %48 = icmp eq i64 %45, 0
 br i1 %48, label %49, label %50

49: ; preds = %41
 store i8 48, ptr %5, align 16
 br label %50

50: ; preds = %49, %41
 %51 = phi i32 [ 1, %49 ], [ 0, %41 ]
 %52 = icmp eq i64 %45, 0
 br i1 %52, label %67, label %53

53: ; preds = %50
 %54 = zext nneg i32 %51 to i64
 br label %55

55: ; preds = %53, %55
 %56 = phi i64 [ %54, %53 ], [ %61, %55 ]
 %57 = phi i64 [ %47, %53 ], [ %63, %55 ]
 %58 = urem i64 %57, 10
 %59 = trunc i64 %58 to i8
 %60 = or disjoint i8 %59, 48
 %61 = add i64 %56, 1
 %62 = getelementptr inbounds [24 x i8], ptr %5, i64 0, i64 %56
 store i8 %60, ptr %62, align 1
 %63 = udiv i64 %57, 10
 %64 = icmp ult i64 %57, 10
 br i1 %64, label %65, label %55

65: ; preds = %55
 %66 = trunc i64 %61 to i32
 br label %67

67: ; preds = %65, %50
 %68 = phi i32 [ %51, %50 ], [ %66, %65 ]
 br i1 %46, label %69, label %71

69: ; preds = %67
 %70 = getelementptr inbounds i8, ptr %43, i64 1
 store i8 45, ptr %43, align 1
 br label %71

71: ; preds = %69, %67
 %72 = phi ptr [ %70, %69 ], [ %43, %67 ]
 %73 = icmp sgt i32 %68, 0
 br i1 %73, label %74, label %84

74: ; preds = %71
 %75 = zext nneg i32 %68 to i64
 br label %76

76: ; preds = %74, %76
 %77 = phi i64 [ %75, %74 ], [ %79, %76 ]
 %78 = phi ptr [ %72, %74 ], [ %82, %76 ]
 %79 = add i64 %77, -1
 %80 = getelementptr inbounds [24 x i8], ptr %5, i64 0, i64 %79
 %81 = load i8, ptr %80, align 1
 %82 = getelementptr inbounds i8, ptr %78, i64 1
 store i8 %81, ptr %78, align 1
 %83 = icmp sgt i64 %77, 1
 br i1 %83, label %76, label %84

84: ; preds = %76, %71
 %85 = phi ptr [ %72, %71 ], [ %82, %76 ]
 %86 = getelementptr inbounds [3 x ptr], ptr @__const.nv_slice.seps, i64 0, i64 %42
 %87 = load ptr, ptr %86, align 8
 %88 = load i8, ptr %87, align 1
 %89 = icmp eq i8 %88, 0
 br i1 %89, label %90, label %94

90: ; preds = %94, %84
 %91 = phi ptr [ %85, %84 ], [ %98, %94 ]
 call void @llvm.lifetime.end.p0(i64 24, ptr %5)
 %92 = add i64 %42, 1
 %93 = icmp eq i64 %92, 3
 br i1 %93, label %40, label %41

94: ; preds = %84, %94
 %95 = phi i8 [ %100, %94 ], [ %88, %84 ]
 %96 = phi ptr [ %99, %94 ], [ %87, %84 ]
 %97 = phi ptr [ %98, %94 ], [ %85, %84 ]
 %98 = getelementptr inbounds i8, ptr %97, i64 1
 store i8 %95, ptr %97, align 1
 %99 = getelementptr inbounds i8, ptr %96, i64 1
 %100 = load i8, ptr %99, align 1
 %101 = icmp eq i8 %100, 0
 br i1 %101, label %90, label %94

102: ; preds = %19, %40
 %103 = icmp sgt i64 %1, 0
 br i1 %103, label %108, label %104

104: ; preds = %118, %102
 %105 = phi ptr [ %0, %102 ], [ %120, %118 ]
 %106 = phi i64 [ 0, %102 ], [ %1, %118 ]
 %107 = icmp slt i64 %106, %2
 br i1 %107, label %123, label %138

108: ; preds = %102, %118
 %109 = phi i64 [ %121, %118 ], [ 0, %102 ]
 %110 = phi ptr [ %120, %118 ], [ %0, %102 ]
 %111 = load i8, ptr %110, align 1
 %112 = icmp sgt i8 %111, -1
 br i1 %112, label %118, label %113

113: ; preds = %108
 %114 = icmp ult i8 %111, -32
 br i1 %114, label %118, label %115

115: ; preds = %113
 %116 = icmp ult i8 %111, -16
 %117 = select i1 %116, i64 3, i64 4
 br label %118

118: ; preds = %115, %113, %108
 %119 = phi i64 [ 1, %108 ], [ 2, %113 ], [ %117, %115 ]
 %120 = getelementptr inbounds i8, ptr %110, i64 %119
 %121 = add i64 %109, 1
 %122 = icmp eq i64 %121, %1
 br i1 %122, label %104, label %108

123: ; preds = %104, %133
 %124 = phi ptr [ %135, %133 ], [ %105, %104 ]
 %125 = phi i64 [ %136, %133 ], [ %106, %104 ]
 %126 = load i8, ptr %124, align 1
 %127 = icmp sgt i8 %126, -1
 br i1 %127, label %133, label %128

128: ; preds = %123
 %129 = icmp ult i8 %126, -32
 br i1 %129, label %133, label %130

130: ; preds = %128
 %131 = icmp ult i8 %126, -16
 %132 = select i1 %131, i64 3, i64 4
 br label %133

133: ; preds = %130, %128, %123
 %134 = phi i64 [ 1, %123 ], [ 2, %128 ], [ %132, %130 ]
 %135 = getelementptr inbounds i8, ptr %124, i64 %134
 %136 = add i64 %125, 1
 %137 = icmp eq i64 %136, %2
 br i1 %137, label %138, label %123

138: ; preds = %133, %104
 %139 = phi ptr [ %105, %104 ], [ %135, %133 ]
 %140 = ptrtoint ptr %139 to i64
 %141 = ptrtoint ptr %105 to i64
 %142 = sub i64 %140, %141
 %143 = add i64 %142, 1
 %144 = tail call ptr @nv_gc_malloc(i64 %143)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %144, ptr align 1 %105, i64 %142, i1 false)
 %145 = getelementptr inbounds i8, ptr %144, i64 %142
 store i8 0, ptr %145, align 1
 ret ptr %144
}


; Function Attrs: 
define ptr @nv_msg_quoted(ptr %0, ptr %1, ptr %2) {
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %5 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %6 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %7 = add i64 %5, %4
 %8 = add i64 %7, %6
 %9 = add i64 %8, 1
 %10 = tail call ptr @nv_gc_malloc(i64 %9)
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
 %71 = tail call ptr @nv_gc_malloc(i64 %70)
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
 %33 = tail call ptr @nv_gc_malloc(i64 %32)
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
 %64 = tail call ptr @nv_gc_malloc(i64 %63)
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
  %buf = call ptr @nv_gc_malloc(i64 %m1)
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

define i32 @nv_dir_names(ptr %p, ptr %lp) {
entry:
  %d = call ptr @opendir(ptr %p)
  %bad = icmp eq ptr %d, null
  br i1 %bad, label %fail, label %go
fail:
  ret i32 1
go:
  %un = alloca [2048 x i8]
  call i32 @uname(ptr %un)
  %c = load i8, ptr %un
  %mac = icmp eq i8 %c, 68
  %off = select i1 %mac, i64 21, i64 19
  %tmp = alloca ptr
  br label %loop
loop:
  %e = call ptr @readdir(ptr %d)
  %end = icmp eq ptr %e, null
  br i1 %end, label %done, label %have
have:
  %nm = getelementptr i8, ptr %e, i64 %off
  %c0 = load i8, ptr %nm
  %dot = icmp eq i8 %c0, 46
  br i1 %dot, label %d1, label %add
d1:
  %p1 = getelementptr i8, ptr %nm, i64 1
  %c1 = load i8, ptr %p1
  %z1 = icmp eq i8 %c1, 0
  br i1 %z1, label %loop, label %d2
d2:
  %dd = icmp eq i8 %c1, 46
  br i1 %dd, label %d3, label %add
d3:
  %p2 = getelementptr i8, ptr %nm, i64 2
  %c2 = load i8, ptr %p2
  %z2 = icmp eq i8 %c2, 0
  br i1 %z2, label %loop, label %add
add:
  %s = call ptr @strdup(ptr %nm)
  store ptr %s, ptr %tmp
  call void @__niv_push(ptr %lp, ptr %tmp, i64 8)
  br label %loop
done:
  call i32 @closedir(ptr %d)
  ret i32 0
}

define i32 @nv_mkdirs(ptr %p) {
entry:
  %n = call i64 @strlen(ptr %p)
  %n1 = add i64 %n, 1
  %buf = call ptr @nv_gc_malloc(i64 %n1)
  call ptr @strcpy(ptr %buf, ptr %p)
  br label %h
h:
  %i = phi i64 [1, %entry], [%i2, %cont]
  %c = icmp slt i64 %i, %n
  br i1 %c, label %body, label %fin
body:
  %cp = getelementptr i8, ptr %buf, i64 %i
  %ch = load i8, ptr %cp
  %sl = icmp eq i8 %ch, 47
  br i1 %sl, label %mk, label %cont
mk:
  store i8 0, ptr %cp
  call i32 @mkdir(ptr %buf, i32 511)
  store i8 47, ptr %cp
  br label %cont
cont:
  %i2 = add i64 %i, 1
  br label %h
fin:
  %r = call i32 @mkdir(ptr %buf, i32 511)
  %ok = icmp eq i32 %r, 0
  br i1 %ok, label %good, label %chk
chk:
  %d = call ptr @opendir(ptr %buf)
  %isd = icmp ne ptr %d, null
  br i1 %isd, label %cl, label %bad
cl:
  call i32 @closedir(ptr %d)
  br label %good
good:
  ret i32 0
bad:
  ret i32 1
}

define i32 @nv_isdir(ptr %p) {
entry:
  %d = call ptr @opendir(ptr %p)
  %n = icmp eq ptr %d, null
  br i1 %n, label %no, label %yes
no:
  ret i32 0
yes:
  call i32 @closedir(ptr %d)
  ret i32 1
}

define i32 @nv_rmcb(ptr %p, ptr %sb, i32 %f, ptr %w) {
  %r = call i32 @remove(ptr %p)
  ret i32 %r
}

define i32 @nv_rmtree(ptr %p) {
  %r = call i32 @nftw(ptr %p, ptr @nv_rmcb, i32 64, i32 9)
  %ok = icmp eq i32 %r, 0
  %z = select i1 %ok, i32 0, i32 1
  ret i32 %z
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
  %buf = call ptr @nv_gc_malloc(i64 48)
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


%"S.JP" = type { %List, i64, ptr }
%"S.Prog" = type { %List, %List, %List, %List, %List, i64, i64 }
%"S.RP" = type { %List, i64, i64, ptr }
%"S.Json" = type { i32, i1, i64, double, ptr, %List, %List, %List }
%"S.RN" = type { i32, i64, %List, i1, %List, %List, ptr, i64, i64, i1, ptr, i64 }
@.s0 = private unnamed_addr constant [3 x i8] c"hi\00"
@.s1 = private unnamed_addr constant [5 x i8] c"dead\00"
@.s2 = private unnamed_addr constant [1 x i8] c"\00"
@.s3 = private unnamed_addr constant [2 x i8] c"\2F\00"
@.s4 = private unnamed_addr constant [3 x i8] c"cs\00"
@.s5 = private unnamed_addr constant [151 x i8] c"a number got too big or too small for its size \28subtract with overflow\29\2E Use a bigger kind \28i128\2C u64 \2E\2E\2E\29 or check the numbers before the calculation\00"
@.s6 = private unnamed_addr constant [146 x i8] c"a number got too big or too small for its size \28add with overflow\29\2E Use a bigger kind \28i128\2C u64 \2E\2E\2E\29 or check the numbers before the calculation\00"
@.s7 = private unnamed_addr constant [151 x i8] c"a number got too big or too small for its size \28multiply with overflow\29\2E Use a bigger kind \28i128\2C u64 \2E\2E\2E\29 or check the numbers before the calculation\00"
@.s8 = private unnamed_addr constant [7 x i8] c"3600\2E0\00"
@.s9 = private unnamed_addr constant [2 x i8] c"c\00"
@.s10 = private unnamed_addr constant [2 x i8] c"p\00"
@.s11 = private unnamed_addr constant [2 x i8] c"0\00"
@.s12 = private unnamed_addr constant [3 x i8] c"pc\00"
@.s13 = private unnamed_addr constant [8 x i8] c"January\00"
@.s14 = private unnamed_addr constant [9 x i8] c"February\00"
@.s15 = private unnamed_addr constant [6 x i8] c"March\00"
@.s16 = private unnamed_addr constant [6 x i8] c"April\00"
@.s17 = private unnamed_addr constant [4 x i8] c"May\00"
@.s18 = private unnamed_addr constant [5 x i8] c"June\00"
@.s19 = private unnamed_addr constant [5 x i8] c"July\00"
@.s20 = private unnamed_addr constant [7 x i8] c"August\00"
@.s21 = private unnamed_addr constant [10 x i8] c"September\00"
@.s22 = private unnamed_addr constant [8 x i8] c"October\00"
@.s23 = private unnamed_addr constant [9 x i8] c"November\00"
@.s24 = private unnamed_addr constant [9 x i8] c"December\00"
@.s25 = private unnamed_addr constant [7 x i8] c"Monday\00"
@.s26 = private unnamed_addr constant [8 x i8] c"Tuesday\00"
@.s27 = private unnamed_addr constant [10 x i8] c"Wednesday\00"
@.s28 = private unnamed_addr constant [9 x i8] c"Thursday\00"
@.s29 = private unnamed_addr constant [7 x i8] c"Friday\00"
@.s30 = private unnamed_addr constant [9 x i8] c"Saturday\00"
@.s31 = private unnamed_addr constant [7 x i8] c"Sunday\00"
@.s32 = private unnamed_addr constant [5 x i8] c"YYYY\00"
@.s33 = private unnamed_addr constant [5 x i8] c"MMMM\00"
@.s34 = private unnamed_addr constant [5 x i8] c"dddd\00"
@.s35 = private unnamed_addr constant [4 x i8] c"MMM\00"
@.s36 = private unnamed_addr constant [4 x i8] c"ddd\00"
@.s37 = private unnamed_addr constant [3 x i8] c"YY\00"
@.s38 = private unnamed_addr constant [3 x i8] c"MM\00"
@.s39 = private unnamed_addr constant [3 x i8] c"DD\00"
@.s40 = private unnamed_addr constant [3 x i8] c"HH\00"
@.s41 = private unnamed_addr constant [3 x i8] c"hh\00"
@.s42 = private unnamed_addr constant [3 x i8] c"mm\00"
@.s43 = private unnamed_addr constant [3 x i8] c"ss\00"
@.s44 = private unnamed_addr constant [2 x i8] c"A\00"
@.s45 = private unnamed_addr constant [7 x i8] c"months\00"
@.s46 = private unnamed_addr constant [5 x i8] c"days\00"
@.s47 = private unnamed_addr constant [3 x i8] c"AM\00"
@.s48 = private unnamed_addr constant [3 x i8] c"PM\00"
@.s49 = private unnamed_addr constant [38 x i8] c"the month must be 1 to 12\2C but it is \00"
@.s50 = private unnamed_addr constant [5 x i8] c"dims\00"
@.s51 = private unnamed_addr constant [7 x i8] c"month \00"
@.s52 = private unnamed_addr constant [5 x i8] c" of \00"
@.s53 = private unnamed_addr constant [6 x i8] c" has \00"
@.s54 = private unnamed_addr constant [23 x i8] c" days\2C but the day is \00"
@.s55 = private unnamed_addr constant [37 x i8] c"the hour must be 0 to 23\2C but it is \00"
@.s56 = private unnamed_addr constant [39 x i8] c"the minute must be 0 to 59\2C but it is \00"
@.s57 = private unnamed_addr constant [39 x i8] c"the second must be 0 to 59\2C but it is \00"
@.s58 = private unnamed_addr constant [14 x i8] c"time\2Emake\28\29\3A \00"
@.s59 = private unnamed_addr constant [12 x i8] c" \28line 310\29\00"
@.s60 = private unnamed_addr constant [28 x i8] c"unwrap\28\29\3A the value is none\00"
@.s61 = private unnamed_addr constant [11 x i8] c"unwrap\28\29\3A \00"
@.s62 = private unnamed_addr constant [4 x i8] c"bad\00"
@.s63 = private unnamed_addr constant [2 x i8] c"\27\00"
@.s64 = private unnamed_addr constant [66 x i8] c"\27 is not a date \2D write it like 2026\2D11\2D19 or 2026\2D11\2D19 10\3A30\3A00\00"
@.s65 = private unnamed_addr constant [2 x i8] c"T\00"
@.s66 = private unnamed_addr constant [2 x i8] c" \00"
@.s67 = private unnamed_addr constant [2 x i8] c"\2D\00"
@.s68 = private unnamed_addr constant [2 x i8] c"\3A\00"
@.s69 = private unnamed_addr constant [5 x i8] c"date\00"
@.s70 = private unnamed_addr constant [3 x i8] c"tm\00"
@.s71 = private unnamed_addr constant [4 x i8] c"utc\00"
@.s72 = private unnamed_addr constant [4 x i8] c"gmt\00"
@.s73 = private unnamed_addr constant [4 x i8] c"0\2E0\00"
@.s74 = private unnamed_addr constant [6 x i8] c"india\00"
@.s75 = private unnamed_addr constant [4 x i8] c"ist\00"
@.s76 = private unnamed_addr constant [8 x i8] c"kolkata\00"
@.s77 = private unnamed_addr constant [6 x i8] c"delhi\00"
@.s78 = private unnamed_addr constant [7 x i8] c"mumbai\00"
@.s79 = private unnamed_addr constant [7 x i8] c"indore\00"
@.s80 = private unnamed_addr constant [4 x i8] c"5\2E5\00"
@.s81 = private unnamed_addr constant [9 x i8] c"pakistan\00"
@.s82 = private unnamed_addr constant [8 x i8] c"karachi\00"
@.s83 = private unnamed_addr constant [4 x i8] c"5\2E0\00"
@.s84 = private unnamed_addr constant [6 x i8] c"nepal\00"
@.s85 = private unnamed_addr constant [10 x i8] c"kathmandu\00"
@.s86 = private unnamed_addr constant [5 x i8] c"5\2E75\00"
@.s87 = private unnamed_addr constant [11 x i8] c"bangladesh\00"
@.s88 = private unnamed_addr constant [6 x i8] c"dhaka\00"
@.s89 = private unnamed_addr constant [4 x i8] c"6\2E0\00"
@.s90 = private unnamed_addr constant [9 x i8] c"thailand\00"
@.s91 = private unnamed_addr constant [8 x i8] c"bangkok\00"
@.s92 = private unnamed_addr constant [4 x i8] c"7\2E0\00"
@.s93 = private unnamed_addr constant [6 x i8] c"china\00"
@.s94 = private unnamed_addr constant [8 x i8] c"beijing\00"
@.s95 = private unnamed_addr constant [10 x i8] c"singapore\00"
@.s96 = private unnamed_addr constant [9 x i8] c"hongkong\00"
@.s97 = private unnamed_addr constant [4 x i8] c"8\2E0\00"
@.s98 = private unnamed_addr constant [6 x i8] c"japan\00"
@.s99 = private unnamed_addr constant [6 x i8] c"tokyo\00"
@.s100 = private unnamed_addr constant [6 x i8] c"korea\00"
@.s101 = private unnamed_addr constant [6 x i8] c"seoul\00"
@.s102 = private unnamed_addr constant [4 x i8] c"9\2E0\00"
@.s103 = private unnamed_addr constant [6 x i8] c"dubai\00"
@.s104 = private unnamed_addr constant [4 x i8] c"uae\00"
@.s105 = private unnamed_addr constant [4 x i8] c"4\2E0\00"
@.s106 = private unnamed_addr constant [7 x i8] c"moscow\00"
@.s107 = private unnamed_addr constant [7 x i8] c"turkey\00"
@.s108 = private unnamed_addr constant [9 x i8] c"istanbul\00"
@.s109 = private unnamed_addr constant [6 x i8] c"saudi\00"
@.s110 = private unnamed_addr constant [7 x i8] c"riyadh\00"
@.s111 = private unnamed_addr constant [4 x i8] c"3\2E0\00"
@.s112 = private unnamed_addr constant [8 x i8] c"newyork\00"
@.s113 = private unnamed_addr constant [8 x i8] c"eastern\00"
@.s114 = private unnamed_addr constant [4 x i8] c"est\00"
@.s115 = private unnamed_addr constant [8 x i8] c"toronto\00"
@.s116 = private unnamed_addr constant [11 x i8] c"washington\00"
@.s117 = private unnamed_addr constant [6 x i8] c"miami\00"
@.s118 = private unnamed_addr constant [8 x i8] c"chicago\00"
@.s119 = private unnamed_addr constant [8 x i8] c"central\00"
@.s120 = private unnamed_addr constant [7 x i8] c"dallas\00"
@.s121 = private unnamed_addr constant [8 x i8] c"houston\00"
@.s122 = private unnamed_addr constant [7 x i8] c"denver\00"
@.s123 = private unnamed_addr constant [9 x i8] c"mountain\00"
@.s124 = private unnamed_addr constant [11 x i8] c"losangeles\00"
@.s125 = private unnamed_addr constant [8 x i8] c"pacific\00"
@.s126 = private unnamed_addr constant [4 x i8] c"pst\00"
@.s127 = private unnamed_addr constant [10 x i8] c"vancouver\00"
@.s128 = private unnamed_addr constant [13 x i8] c"sanfrancisco\00"
@.s129 = private unnamed_addr constant [8 x i8] c"seattle\00"
@.s130 = private unnamed_addr constant [7 x i8] c"london\00"
@.s131 = private unnamed_addr constant [3 x i8] c"uk\00"
@.s132 = private unnamed_addr constant [7 x i8] c"dublin\00"
@.s133 = private unnamed_addr constant [7 x i8] c"lisbon\00"
@.s134 = private unnamed_addr constant [6 x i8] c"paris\00"
@.s135 = private unnamed_addr constant [7 x i8] c"berlin\00"
@.s136 = private unnamed_addr constant [5 x i8] c"rome\00"
@.s137 = private unnamed_addr constant [7 x i8] c"madrid\00"
@.s138 = private unnamed_addr constant [10 x i8] c"amsterdam\00"
@.s139 = private unnamed_addr constant [7 x i8] c"europe\00"
@.s140 = private unnamed_addr constant [4 x i8] c"cet\00"
@.s141 = private unnamed_addr constant [7 x i8] c"vienna\00"
@.s142 = private unnamed_addr constant [7 x i8] c"zurich\00"
@.s143 = private unnamed_addr constant [10 x i8] c"stockholm\00"
@.s144 = private unnamed_addr constant [5 x i8] c"oslo\00"
@.s145 = private unnamed_addr constant [4 x i8] c"1\2E0\00"
@.s146 = private unnamed_addr constant [7 x i8] c"athens\00"
@.s147 = private unnamed_addr constant [9 x i8] c"helsinki\00"
@.s148 = private unnamed_addr constant [5 x i8] c"kyiv\00"
@.s149 = private unnamed_addr constant [10 x i8] c"bucharest\00"
@.s150 = private unnamed_addr constant [4 x i8] c"2\2E0\00"
@.s151 = private unnamed_addr constant [7 x i8] c"sydney\00"
@.s152 = private unnamed_addr constant [10 x i8] c"melbourne\00"
@.s153 = private unnamed_addr constant [9 x i8] c"canberra\00"
@.s154 = private unnamed_addr constant [5 x i8] c"10\2E0\00"
@.s155 = private unnamed_addr constant [9 x i8] c"auckland\00"
@.s156 = private unnamed_addr constant [11 x i8] c"newzealand\00"
@.s157 = private unnamed_addr constant [5 x i8] c"12\2E0\00"
@.s158 = private unnamed_addr constant [8 x i8] c"86400\2E0\00"
@.s159 = private unnamed_addr constant [47 x i8] c"ask\28\29\3A the input ended \28nobody typed anything\29\00"
@.s160 = private unnamed_addr constant [12 x i8] c" \28line 492\29\00"
@.s161 = private unnamed_addr constant [2 x i8] c"\0D\00"
@.s162 = private unnamed_addr constant [39 x i8] c"That is not a whole number\2C try again\2E\00"
@.s163 = private unnamed_addr constant [57 x i8] c"That is not a whole number that is 0 or more\2C try again\2E\00"
@.s164 = private unnamed_addr constant [33 x i8] c"That is not a number\2C try again\2E\00"
@.s165 = private unnamed_addr constant [4 x i8] c"yes\00"
@.s166 = private unnamed_addr constant [2 x i8] c"y\00"
@.s167 = private unnamed_addr constant [5 x i8] c"true\00"
@.s168 = private unnamed_addr constant [3 x i8] c"on\00"
@.s169 = private unnamed_addr constant [2 x i8] c"1\00"
@.s170 = private unnamed_addr constant [3 x i8] c"no\00"
@.s171 = private unnamed_addr constant [2 x i8] c"n\00"
@.s172 = private unnamed_addr constant [6 x i8] c"false\00"
@.s173 = private unnamed_addr constant [4 x i8] c"off\00"
@.s174 = private unnamed_addr constant [39 x i8] c"Type exactly one character\2C try again\2E\00"
@.s175 = private unnamed_addr constant [27 x i8] c"Type yes or no\2C try again\2E\00"
@.s176 = private unnamed_addr constant [29 x i8] c"average\28\29\3A the list is empty\00"
@.s177 = private unnamed_addr constant [12 x i8] c" \28line 738\29\00"
@.s178 = private unnamed_addr constant [12 x i8] c" \28line 749\29\00"
@.s179 = private unnamed_addr constant [2 x i8] c"\2E\00"
@.s180 = private unnamed_addr constant [6 x i8] c"parts\00"
@.s181 = private unnamed_addr constant [2 x i8] c"e\00"
@.s182 = private unnamed_addr constant [2 x i8] c"E\00"
@.s183 = private unnamed_addr constant [4 x i8] c"out\00"
@.s184 = private unnamed_addr constant [17 x i8] c"0123456789abcdef\00"
@.s185 = private unnamed_addr constant [5 x i8] c"digs\00"
@.s186 = private unnamed_addr constant [2 x i8] c"r\00"
@.s187 = private unnamed_addr constant [2 x i8] c"t\00"
@.s188 = private unnamed_addr constant [5 x i8] c"0000\00"
@.s189 = private unnamed_addr constant [2 x i8] c"u\00"
@.s190 = private unnamed_addr constant [2 x i8] c"\0A\00"
@.s191 = private unnamed_addr constant [3 x i8] c"  \00"
@.s192 = private unnamed_addr constant [5 x i8] c"null\00"
@.s193 = private unnamed_addr constant [3 x i8] c"\5B\5D\00"
@.s194 = private unnamed_addr constant [2 x i8] c"\5B\00"
@.s195 = private unnamed_addr constant [2 x i8] c"\2C\00"
@.s196 = private unnamed_addr constant [3 x i8] c"xs\00"
@.s197 = private unnamed_addr constant [2 x i8] c"\5D\00"
@.s198 = private unnamed_addr constant [3 x i8] c"ks\00"
@.s199 = private unnamed_addr constant [3 x i8] c"vs\00"
@.s200 = private unnamed_addr constant [8 x i8] c"p\2Echars\00"
@.s201 = private unnamed_addr constant [24 x i8] c"not valid json at line \00"
@.s202 = private unnamed_addr constant [10 x i8] c"\2C column \00"
@.s203 = private unnamed_addr constant [3 x i8] c"\3A \00"
@.s204 = private unnamed_addr constant [3 x i8] c"wc\00"
@.s205 = private unnamed_addr constant [2 x i8] c"\09\00"
@.s206 = private unnamed_addr constant [9 x i8] c"a wrong \00"
@.s207 = private unnamed_addr constant [7 x i8] c"u code\00"
@.s208 = private unnamed_addr constant [13 x i8] c" in the text\00"
@.s209 = private unnamed_addr constant [23 x i8] c"a text has no closing \00"
@.s210 = private unnamed_addr constant [22 x i8] c"it is nested too deep\00"
@.s211 = private unnamed_addr constant [25 x i8] c"the text ended too early\00"
@.s212 = private unnamed_addr constant [11 x i8] c"a name in \00"
@.s213 = private unnamed_addr constant [7 x i8] c"quotes\00"
@.s214 = private unnamed_addr constant [14 x i8] c" was expected\00"
@.s215 = private unnamed_addr constant [34 x i8] c"a \27\3A\27 was expected after the name\00"
@.s216 = private unnamed_addr constant [11 x i8] c"a \27\2C\27 or \27\00"
@.s217 = private unnamed_addr constant [15 x i8] c"\27 was expected\00"
@.s218 = private unnamed_addr constant [26 x i8] c"a \27\2C\27 or \27\5D\27 was expected\00"
@.s219 = private unnamed_addr constant [13 x i8] c"unknown word\00"
@.s220 = private unnamed_addr constant [21 x i8] c"this is not a number\00"
@.s221 = private unnamed_addr constant [33 x i8] c"a value was expected \28a number\2C \00"
@.s222 = private unnamed_addr constant [5 x i8] c"text\00"
@.s223 = private unnamed_addr constant [33 x i8] c"\2C true\2C false\2C null\2C \5B \5D or \7B \7D\29\00"
@.s224 = private unnamed_addr constant [37 x i8] c"something extra came after the value\00"
@.s225 = private unnamed_addr constant [22 x i8] c"9000000000000000000\2E0\00"
@.s226 = private unnamed_addr constant [154 x i8] c"a number got too big or too small for its size \28shift right with overflow\29\2E Use a bigger kind \28i128\2C u64 \2E\2E\2E\29 or check the numbers before the calculation\00"
@.s227 = private unnamed_addr constant [153 x i8] c"a number got too big or too small for its size \28shift left with overflow\29\2E Use a bigger kind \28i128\2C u64 \2E\2E\2E\29 or check the numbers before the calculation\00"
@.s228 = private unnamed_addr constant [9 x i8] c"00000000\00"
@.s229 = private unnamed_addr constant [3 x i8] c"00\00"
@.s230 = private unnamed_addr constant [2 x i8] c"m\00"
@.s231 = private unnamed_addr constant [2 x i8] c"w\00"
@.s232 = private unnamed_addr constant [2 x i8] c"v\00"
@.s233 = private unnamed_addr constant [3 x i8] c"kk\00"
@.s234 = private unnamed_addr constant [2 x i8] c"h\00"
@.s235 = private unnamed_addr constant [3 x i8] c"sh\00"
@.s236 = private unnamed_addr constant [65 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789\2B\2F\00"
@.s237 = private unnamed_addr constant [5 x i8] c"data\00"
@.s238 = private unnamed_addr constant [3 x i8] c"tb\00"
@.s239 = private unnamed_addr constant [2 x i8] c"\3D\00"
@.s240 = private unnamed_addr constant [25 x i8] c"\27 is not a base64 letter\00"
@.s241 = private unnamed_addr constant [31 x i8] c"the decoded bytes are not text\00"
@.s242 = private unnamed_addr constant [7 x i8] c"p\2Erp\5Fc\00"
@.s243 = private unnamed_addr constant [6 x i8] c"items\00"
@.s244 = private unnamed_addr constant [22 x i8] c"a \27\28\27 is never closed\00"
@.s245 = private unnamed_addr constant [22 x i8] c"a \27\5B\27 is never closed\00"
@.s246 = private unnamed_addr constant [4 x i8] c"a \27\00"
@.s247 = private unnamed_addr constant [13 x i8] c"\27 at the end\00"
@.s248 = private unnamed_addr constant [11 x i8] c"the range \00"
@.s249 = private unnamed_addr constant [14 x i8] c" is backwards\00"
@.s250 = private unnamed_addr constant [34 x i8] c"\27 has nothing before it to repeat\00"
@.s251 = private unnamed_addr constant [7 x i8] c"g\2Epg\5Fa\00"
@.s252 = private unnamed_addr constant [7 x i8] c"g\2Epg\5Fb\00"
@.s253 = private unnamed_addr constant [27 x i8] c"a \27\29\27 has no \27\28\27 before it\00"
@.s254 = private unnamed_addr constant [18 x i8] c"\28\29\3A the pattern \27\00"
@.s255 = private unnamed_addr constant [17 x i8] c"\27 is not right\3A \00"
@.s256 = private unnamed_addr constant [13 x i8] c" \28line 2395\29\00"
@.s257 = private unnamed_addr constant [8 x i8] c"g\2Epg\5Fop\00"
@.s258 = private unnamed_addr constant [6 x i8] c"slots\00"
@.s259 = private unnamed_addr constant [2 x i8] c"s\00"
@.s260 = private unnamed_addr constant [10 x i8] c"g\2Epg\5Fsets\00"
@.s261 = private unnamed_addr constant [7 x i8] c"g\2Epg\5Fc\00"
@.s262 = private unnamed_addr constant [6 x i8] c"stack\00"
@.s263 = private unnamed_addr constant [14 x i8] c"regex\2Ematches\00"
@.s264 = private unnamed_addr constant [11 x i8] c"regex\2Efind\00"
@.s265 = private unnamed_addr constant [15 x i8] c"regex\2Efind\5Fall\00"
@.s266 = private unnamed_addr constant [13 x i8] c"regex\2Egroups\00"
@.s267 = private unnamed_addr constant [14 x i8] c"regex\2Ereplace\00"
@.s268 = private unnamed_addr constant [12 x i8] c"regex\2Esplit\00"
@.s269 = private unnamed_addr constant [17 x i8] c"0123456789ABCDEF\00"
@.s270 = private unnamed_addr constant [2 x i8] c"\25\00"
@.s271 = private unnamed_addr constant [2 x i8] c"b\00"
@.s272 = private unnamed_addr constant [14 x i8] c"\27\25\27 at place \00"
@.s273 = private unnamed_addr constant [37 x i8] c" must be followed by two hex letters\00"
@.s274 = private unnamed_addr constant [2 x i8] c"\3F\00"
@.s275 = private unnamed_addr constant [2 x i8] c"\23\00"
@.s276 = private unnamed_addr constant [2 x i8] c"\26\00"
@.s277 = private unnamed_addr constant [13 x i8] c" has no key \00"
@.s278 = private unnamed_addr constant [4 x i8] c"\3A\2F\2F\00"
@.s279 = private unnamed_addr constant [56 x i8] c"\27 is not a web address \2D it needs a start like https\3A\2F\2F\00"
@.s280 = private unnamed_addr constant [6 x i8] c"https\00"
@.s281 = private unnamed_addr constant [4 x i8] c"443\00"
@.s282 = private unnamed_addr constant [5 x i8] c"http\00"
@.s283 = private unnamed_addr constant [3 x i8] c"80\00"
@.s284 = private unnamed_addr constant [4 x i8] c"acs\00"
@.s285 = private unnamed_addr constant [19 x i8] c"\27 has no host name\00"
@.s286 = private unnamed_addr constant [7 x i8] c"scheme\00"
@.s287 = private unnamed_addr constant [5 x i8] c"host\00"
@.s288 = private unnamed_addr constant [5 x i8] c"port\00"
@.s289 = private unnamed_addr constant [5 x i8] c"path\00"
@.s290 = private unnamed_addr constant [6 x i8] c"query\00"
@.s291 = private unnamed_addr constant [9 x i8] c"fragment\00"
@.s292 = private unnamed_addr constant [120 x i8] c"https needs the program \27curl\27 on this computer \28Niv has no secure\2Dconnection part yet\29\3B plain http\3A\2F\2F works without it\00"
@.s293 = private unnamed_addr constant [57 x i8] c"only http\3A\2F\2F and https\3A\2F\2F addresses can be fetched\2C not \00"
@.s294 = private unnamed_addr constant [19 x i8] c"too many redirects\00"
@.s295 = private unnamed_addr constant [4 x i8] c"GET\00"
@.s296 = private unnamed_addr constant [21 x i8] c"the server answered \00"
@.s297 = private unnamed_addr constant [5 x i8] c"POST\00"
@.s298 = private unnamed_addr constant [3 x i8] c"\2Dc\00"
@.s299 = private unnamed_addr constant [3 x i8] c"rb\00"
@.s300 = private unnamed_addr constant [18 x i8] c"it does not exist\00"
@.s301 = private unnamed_addr constant [14 x i8] c"no permission\00"
@.s302 = private unnamed_addr constant [14 x i8] c"cannot read \27\00"
@.s303 = private unnamed_addr constant [4 x i8] c"\27\3A \00"
@.s304 = private unnamed_addr constant [5 x i8] c"\2Etmp\00"
@.s305 = private unnamed_addr constant [3 x i8] c"wb\00"
@.s306 = private unnamed_addr constant [15 x i8] c"cannot write \27\00"
@.s307 = private unnamed_addr constant [14 x i8] c"cannot move \27\00"
@.s308 = private unnamed_addr constant [2 x i8] c"\2B\00"
@.s309 = private unnamed_addr constant [61 x i8] c"u64\28\29\3A the number does not fit\3A TryFromIntError\28NegOverflow\29\00"
@.s310 = private unnamed_addr constant [61 x i8] c"u64\28\29\3A the number does not fit\3A TryFromIntError\28PosOverflow\29\00"
@.s311 = private unnamed_addr constant [25 x i8] c"min\28\29\3A the list is empty\00"
@.s312 = private unnamed_addr constant [13 x i8] c" \28line 3235\29\00"
@.s313 = private unnamed_addr constant [25 x i8] c"max\28\29\3A the list is empty\00"
@.s314 = private unnamed_addr constant [13 x i8] c" \28line 3248\29\00"
@.s315 = private unnamed_addr constant [13 x i8] c" \28line 3261\29\00"
@.s316 = private unnamed_addr constant [13 x i8] c" \28line 3288\29\00"
@.s317 = private unnamed_addr constant [13 x i8] c" \28line 3301\29\00"
@.s318 = private unnamed_addr constant [13 x i8] c" \28line 3314\29\00"
@.s319 = private unnamed_addr constant [62 x i8] c"u128\28\29\3A the number does not fit\3A TryFromIntError\28NegOverflow\29\00"
@.s320 = private unnamed_addr constant [13 x i8] c" \28line 3341\29\00"
@.s321 = private unnamed_addr constant [13 x i8] c" \28line 3354\29\00"
@.s322 = private unnamed_addr constant [13 x i8] c" \28line 3367\29\00"
define void @"nv.helper"() {
entry:
  br label %start
start:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s0)
  call i32 @putchar(i32 10)
  ret void
}
define void @"nv.used"(i64 %a0) {
entry:
  %v2 = alloca i64
  %v3 = alloca i64
  %v4 = alloca i64
  %v5 = alloca i64
  store i64 %a0, ptr %v2
  br label %start
start:
  store i64 5, ptr %v3
  store i64 1, ptr %v4
  store i64 3, ptr %v5
  br label %chead6
chead6:
  %t10 = load i64, ptr %v4
  %t11 = load i64, ptr %v5
  %t12 = icmp slt i64 %t10, %t11
  br i1 %t12, label %cbody7, label %cdone9
cbody7:
  %t13 = load i64, ptr %v4
  %t14 = call ptr @__niv_int_str(i64 %t13)
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr %t14)
  call i32 @putchar(i32 10)
  br label %cdone9
dead16:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s1)
  call i32 @putchar(i32 10)
  br label %cstep8
cstep8:
  %t17 = load i64, ptr %v4
  %t18 = add i64 %t17, 1
  store i64 %t18, ptr %v4
  br label %chead6
cdone9:
  ret void
}
define ptr @"nv.path_join"(ptr %a0, ptr %a1) {
entry:
  %v19 = alloca ptr
  %v20 = alloca ptr
  store ptr %a0, ptr %v19
  store ptr %a1, ptr %v20
  br label %start
start:
  %t22 = load ptr, ptr %v19
  %t24 = call i32 @strcmp(ptr %t22, ptr @.s2)
  %t23 = icmp eq i32 %t24, 0
  br i1 %t23, label %then25, label %else26
then25:
  %t27 = load ptr, ptr %v20
  ret ptr %t27
else26:
  br label %endif21
endif21:
  %t29 = load ptr, ptr %v19
  %t30 = call i32 @nv_ends(ptr %t29, ptr @.s3)
  %t31 = icmp ne i32 %t30, 0
  br i1 %t31, label %then32, label %else33
then32:
  %t34 = load ptr, ptr %v19
  %t35 = load ptr, ptr %v20
  %t36 = call ptr @__niv_cat(ptr %t34, ptr %t35)
  ret ptr %t36
else33:
  br label %endif28
endif28:
  %t37 = load ptr, ptr %v19
  %t38 = call ptr @__niv_cat(ptr %t37, ptr @.s3)
  %t39 = load ptr, ptr %v20
  %t40 = call ptr @__niv_cat(ptr %t38, ptr %t39)
  ret ptr %t40
}
define i64 @"nv.last_index"(ptr %a0, i32 %a1) {
entry:
  %v41 = alloca ptr
  %v42 = alloca i32
  %v44 = alloca %List
  %v46 = alloca %List
  %v48 = alloca i64
  %v51 = alloca i64
  %v52 = alloca i64
  store ptr %a0, ptr %v41
  store i32 %a1, ptr %v42
  br label %start
start:
  %t43 = load ptr, ptr %v41
  call void @nv_chars(ptr %v44, ptr %t43)
  %t45 = load %List, ptr %v44
  store %List %t45, ptr %v46
  %t47 = sub i64 0, 1
  store i64 %t47, ptr %v48
  %t49 = load %List, ptr %v46
  %t50 = extractvalue %List %t49, 0
  store i64 0, ptr %v51
  store i64 %t50, ptr %v52
  br label %chead53
chead53:
  %t57 = load i64, ptr %v51
  %t58 = load i64, ptr %v52
  %t59 = icmp slt i64 %t57, %t58
  br i1 %t59, label %cbody54, label %cdone56
cbody54:
  %t61 = load i64, ptr %v51
  %t62 = getelementptr %List, ptr %v46, i32 0, i32 0
  %t63 = load i64, ptr %t62
  %t64 = call i64 @__niv_idx(i64 %t63, i64 %t61, ptr @.s4)
  %t65 = getelementptr %List, ptr %v46, i32 0, i32 2
  %t66 = load ptr, ptr %t65
  %t67 = getelementptr i32, ptr %t66, i64 %t64
  %t68 = load i32, ptr %t67
  %t69 = load i32, ptr %v42
  %t70 = icmp eq i32 %t68, %t69
  br i1 %t70, label %then71, label %else72
then71:
  %t73 = load i64, ptr %v51
  store i64 %t73, ptr %v48
  br label %endif60
else72:
  br label %endif60
endif60:
  br label %cstep55
cstep55:
  %t74 = load i64, ptr %v51
  %t75 = add i64 %t74, 1
  store i64 %t75, ptr %v51
  br label %chead53
cdone56:
  %t76 = load i64, ptr %v48
  ret i64 %t76
}
define ptr @"nv.no_end_slash"(ptr %a0) {
entry:
  %v77 = alloca ptr
  %v79 = alloca ptr
  %v86 = alloca i1
  store ptr %a0, ptr %v77
  br label %start
start:
  %t78 = load ptr, ptr %v77
  store ptr %t78, ptr %v79
  br label %head80
head80:
  %t83 = load ptr, ptr %v79
  %t84 = call i64 @__niv_ulen(ptr %t83)
  %t85 = icmp sgt i64 %t84, 1
  store i1 %t85, ptr %v86
  br i1 %t85, label %rhs87, label %done88
rhs87:
  %t89 = load ptr, ptr %v79
  %t90 = call i32 @nv_ends(ptr %t89, ptr @.s3)
  %t91 = icmp ne i32 %t90, 0
  store i1 %t91, ptr %v86
  br label %done88
done88:
  %t92 = load i1, ptr %v86
  br i1 %t92, label %body81, label %done82
body81:
  %t93 = load ptr, ptr %v79
  %t94 = load ptr, ptr %v79
  %t95 = call i64 @__niv_ulen(ptr %t94)
  %t97 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t95, i64 1)
  %t96 = extractvalue { i64, i1 } %t97, 0
  %t98 = extractvalue { i64, i1 } %t97, 1
  br i1 %t98, label %szbad99, label %szok100
szbad99:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok100:
  %t101 = call ptr @nv_slice(ptr %t93, i64 0, i64 %t96)
  store ptr %t101, ptr %v79
  br label %head80
done82:
  %t102 = load ptr, ptr %v79
  ret ptr %t102
}
define ptr @"nv.path_name"(ptr %a0) {
entry:
  %v103 = alloca ptr
  %v106 = alloca ptr
  %v115 = alloca i64
  store ptr %a0, ptr %v103
  br label %start
start:
  %t104 = load ptr, ptr %v103
  %t105 = call ptr @"nv.no_end_slash"(ptr %t104)
  store ptr %t105, ptr %v106
  %t108 = load ptr, ptr %v106
  %t110 = call i32 @strcmp(ptr %t108, ptr @.s3)
  %t109 = icmp eq i32 %t110, 0
  br i1 %t109, label %then111, label %else112
then111:
  ret ptr @.s2
else112:
  br label %endif107
endif107:
  %t113 = load ptr, ptr %v106
  %t114 = call i64 @"nv.last_index"(ptr %t113, i32 47)
  store i64 %t114, ptr %v115
  %t116 = load ptr, ptr %v106
  %t117 = load i64, ptr %v115
  %t119 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t117, i64 1)
  %t118 = extractvalue { i64, i1 } %t119, 0
  %t120 = extractvalue { i64, i1 } %t119, 1
  br i1 %t120, label %szbad121, label %szok122
szbad121:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok122:
  %t123 = load ptr, ptr %v106
  %t124 = call i64 @__niv_ulen(ptr %t123)
  %t125 = call ptr @nv_slice(ptr %t116, i64 %t118, i64 %t124)
  ret ptr %t125
}
define ptr @"nv.path_folder"(ptr %a0) {
entry:
  %v126 = alloca ptr
  %v129 = alloca ptr
  %v132 = alloca i64
  store ptr %a0, ptr %v126
  br label %start
start:
  %t127 = load ptr, ptr %v126
  %t128 = call ptr @"nv.no_end_slash"(ptr %t127)
  store ptr %t128, ptr %v129
  %t130 = load ptr, ptr %v129
  %t131 = call i64 @"nv.last_index"(ptr %t130, i32 47)
  store i64 %t131, ptr %v132
  %t134 = load i64, ptr %v132
  %t135 = icmp slt i64 %t134, 0
  br i1 %t135, label %then136, label %else137
then136:
  ret ptr @.s2
else137:
  br label %endif133
endif133:
  %t139 = load i64, ptr %v132
  %t140 = icmp eq i64 %t139, 0
  br i1 %t140, label %then141, label %else142
then141:
  ret ptr @.s3
else142:
  br label %endif138
endif138:
  %t143 = load ptr, ptr %v129
  %t144 = load i64, ptr %v132
  %t145 = call ptr @nv_slice(ptr %t143, i64 0, i64 %t144)
  ret ptr %t145
}
define ptr @"nv.path_stem"(ptr %a0) {
entry:
  %v146 = alloca ptr
  %v149 = alloca ptr
  %v152 = alloca i64
  store ptr %a0, ptr %v146
  br label %start
start:
  %t147 = load ptr, ptr %v146
  %t148 = call ptr @"nv.path_name"(ptr %t147)
  store ptr %t148, ptr %v149
  %t150 = load ptr, ptr %v149
  %t151 = call i64 @"nv.last_index"(ptr %t150, i32 46)
  store i64 %t151, ptr %v152
  %t154 = load i64, ptr %v152
  %t155 = icmp sle i64 %t154, 0
  br i1 %t155, label %then156, label %else157
then156:
  %t158 = load ptr, ptr %v149
  ret ptr %t158
else157:
  br label %endif153
endif153:
  %t159 = load ptr, ptr %v149
  %t160 = load i64, ptr %v152
  %t161 = call ptr @nv_slice(ptr %t159, i64 0, i64 %t160)
  ret ptr %t161
}
define ptr @"nv.path_extension"(ptr %a0) {
entry:
  %v162 = alloca ptr
  %v165 = alloca ptr
  %v168 = alloca i64
  store ptr %a0, ptr %v162
  br label %start
start:
  %t163 = load ptr, ptr %v162
  %t164 = call ptr @"nv.path_name"(ptr %t163)
  store ptr %t164, ptr %v165
  %t166 = load ptr, ptr %v165
  %t167 = call i64 @"nv.last_index"(ptr %t166, i32 46)
  store i64 %t167, ptr %v168
  %t170 = load i64, ptr %v168
  %t171 = icmp sle i64 %t170, 0
  br i1 %t171, label %then172, label %else173
then172:
  ret ptr @.s2
else173:
  br label %endif169
endif169:
  %t174 = load ptr, ptr %v165
  %t175 = load i64, ptr %v168
  %t177 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t175, i64 1)
  %t176 = extractvalue { i64, i1 } %t177, 0
  %t178 = extractvalue { i64, i1 } %t177, 1
  br i1 %t178, label %szbad179, label %szok180
szbad179:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok180:
  %t181 = load ptr, ptr %v165
  %t182 = call i64 @__niv_ulen(ptr %t181)
  %t183 = call ptr @nv_slice(ptr %t174, i64 %t176, i64 %t182)
  ret ptr %t183
}
define i64 @"nv.math_gcd"(i64 %a0, i64 %a1) {
entry:
  %v184 = alloca i64
  %v185 = alloca i64
  %v188 = alloca i64
  %v191 = alloca i64
  %v203 = alloca i64
  store i64 %a0, ptr %v184
  store i64 %a1, ptr %v185
  br label %start
start:
  %t186 = load i64, ptr %v184
  %t187 = call i64 @llvm.abs.i64(i64 %t186, i1 false)
  store i64 %t187, ptr %v188
  %t189 = load i64, ptr %v185
  %t190 = call i64 @llvm.abs.i64(i64 %t189, i1 false)
  store i64 %t190, ptr %v191
  br label %head192
head192:
  %t195 = load i64, ptr %v191
  %t196 = icmp ne i64 %t195, 0
  br i1 %t196, label %body193, label %done194
body193:
  %t197 = load i64, ptr %v188
  %t198 = load i64, ptr %v191
  %t200 = icmp eq i64 %t198, 0
  br i1 %t200, label %div0201, label %divok202
div0201:
  call void @__niv_div0()
  unreachable
divok202:
  %t199 = srem i64 %t197, %t198
  store i64 %t199, ptr %v203
  %t204 = load i64, ptr %v191
  store i64 %t204, ptr %v188
  %t205 = load i64, ptr %v203
  store i64 %t205, ptr %v191
  br label %head192
done194:
  %t206 = load i64, ptr %v188
  ret i64 %t206
}
define i64 @"nv.math_lcm"(i64 %a0, i64 %a1) {
entry:
  %v207 = alloca i64
  %v208 = alloca i64
  %v212 = alloca i1
  store i64 %a0, ptr %v207
  store i64 %a1, ptr %v208
  br label %start
start:
  %t210 = load i64, ptr %v207
  %t211 = icmp eq i64 %t210, 0
  store i1 %t211, ptr %v212
  br i1 %t211, label %done214, label %rhs213
rhs213:
  %t215 = load i64, ptr %v208
  %t216 = icmp eq i64 %t215, 0
  store i1 %t216, ptr %v212
  br label %done214
done214:
  %t217 = load i1, ptr %v212
  br i1 %t217, label %then218, label %else219
then218:
  ret i64 0
else219:
  br label %endif209
endif209:
  %t220 = load i64, ptr %v207
  %t221 = load i64, ptr %v207
  %t222 = load i64, ptr %v208
  %t223 = call i64 @"nv.math_gcd"(i64 %t221, i64 %t222)
  %t225 = icmp eq i64 %t223, 0
  br i1 %t225, label %div0226, label %divok227
div0226:
  call void @__niv_div0()
  unreachable
divok227:
  %t224 = sdiv i64 %t220, %t223
  %t228 = load i64, ptr %v208
  %t230 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t224, i64 %t228)
  %t229 = extractvalue { i64, i1 } %t230, 0
  %t231 = extractvalue { i64, i1 } %t230, 1
  br i1 %t231, label %szbad232, label %szok233
szbad232:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok233:
  %t234 = call i64 @llvm.abs.i64(i64 %t229, i1 false)
  ret i64 %t234
}
define i64 @"nv.math_factorial"(i64 %a0) {
entry:
  %v235 = alloca i64
  %v236 = alloca i64
  %v238 = alloca i64
  %v239 = alloca i64
  store i64 %a0, ptr %v235
  br label %start
start:
  store i64 1, ptr %v236
  %t237 = load i64, ptr %v235
  store i64 2, ptr %v238
  store i64 %t237, ptr %v239
  br label %chead240
chead240:
  %t244 = load i64, ptr %v238
  %t245 = load i64, ptr %v239
  %t246 = icmp sle i64 %t244, %t245
  br i1 %t246, label %cbody241, label %cdone243
cbody241:
  %t247 = load i64, ptr %v236
  %t248 = load i64, ptr %v238
  %t250 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t247, i64 %t248)
  %t249 = extractvalue { i64, i1 } %t250, 0
  %t251 = extractvalue { i64, i1 } %t250, 1
  br i1 %t251, label %szbad252, label %szok253
szbad252:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok253:
  store i64 %t249, ptr %v236
  br label %cstep242
cstep242:
  %t254 = load i64, ptr %v238
  %t255 = add i64 %t254, 1
  store i64 %t255, ptr %v238
  br label %chead240
cdone243:
  %t256 = load i64, ptr %v236
  ret i64 %t256
}
define i1 @"nv.math_is_prime"(i64 %a0) {
entry:
  %v257 = alloca i64
  %v263 = alloca i64
  store i64 %a0, ptr %v257
  br label %start
start:
  %t259 = load i64, ptr %v257
  %t260 = icmp slt i64 %t259, 2
  br i1 %t260, label %then261, label %else262
then261:
  ret i1 false
else262:
  br label %endif258
endif258:
  store i64 2, ptr %v263
  br label %head264
head264:
  %t267 = load i64, ptr %v263
  %t268 = load i64, ptr %v263
  %t270 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t267, i64 %t268)
  %t269 = extractvalue { i64, i1 } %t270, 0
  %t271 = extractvalue { i64, i1 } %t270, 1
  br i1 %t271, label %szbad272, label %szok273
szbad272:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok273:
  %t274 = load i64, ptr %v257
  %t275 = icmp sle i64 %t269, %t274
  br i1 %t275, label %body265, label %done266
body265:
  %t277 = load i64, ptr %v257
  %t278 = load i64, ptr %v263
  %t280 = icmp eq i64 %t278, 0
  br i1 %t280, label %div0281, label %divok282
div0281:
  call void @__niv_div0()
  unreachable
divok282:
  %t279 = srem i64 %t277, %t278
  %t283 = icmp eq i64 %t279, 0
  br i1 %t283, label %then284, label %else285
then284:
  ret i1 false
else285:
  br label %endif276
endif276:
  %t286 = load i64, ptr %v263
  %t288 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t286, i64 1)
  %t287 = extractvalue { i64, i1 } %t288, 0
  %t289 = extractvalue { i64, i1 } %t288, 1
  br i1 %t289, label %szbad290, label %szok291
szbad290:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok291:
  store i64 %t287, ptr %v263
  br label %head264
done266:
  ret i1 true
}
define i64 @"nv.t_div"(i64 %a0, i64 %a1) {
entry:
  %v292 = alloca i64
  %v293 = alloca i64
  %v300 = alloca i64
  store i64 %a0, ptr %v292
  store i64 %a1, ptr %v293
  br label %start
start:
  %t294 = load i64, ptr %v292
  %t295 = load i64, ptr %v293
  %t297 = icmp eq i64 %t295, 0
  br i1 %t297, label %div0298, label %divok299
div0298:
  call void @__niv_div0()
  unreachable
divok299:
  %t296 = sdiv i64 %t294, %t295
  store i64 %t296, ptr %v300
  %t302 = load i64, ptr %v292
  %t303 = load i64, ptr %v293
  %t305 = icmp eq i64 %t303, 0
  br i1 %t305, label %div0306, label %divok307
div0306:
  call void @__niv_div0()
  unreachable
divok307:
  %t304 = srem i64 %t302, %t303
  %t308 = icmp slt i64 %t304, 0
  br i1 %t308, label %then309, label %else310
then309:
  %t311 = load i64, ptr %v300
  %t313 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t311, i64 1)
  %t312 = extractvalue { i64, i1 } %t313, 0
  %t314 = extractvalue { i64, i1 } %t313, 1
  br i1 %t314, label %szbad315, label %szok316
szbad315:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok316:
  store i64 %t312, ptr %v300
  br label %endif301
else310:
  br label %endif301
endif301:
  %t317 = load i64, ptr %v300
  ret i64 %t317
}
define i64 @"nv.t_mod"(i64 %a0, i64 %a1) {
entry:
  %v318 = alloca i64
  %v319 = alloca i64
  %v326 = alloca i64
  store i64 %a0, ptr %v318
  store i64 %a1, ptr %v319
  br label %start
start:
  %t320 = load i64, ptr %v318
  %t321 = load i64, ptr %v319
  %t323 = icmp eq i64 %t321, 0
  br i1 %t323, label %div0324, label %divok325
div0324:
  call void @__niv_div0()
  unreachable
divok325:
  %t322 = srem i64 %t320, %t321
  store i64 %t322, ptr %v326
  %t328 = load i64, ptr %v326
  %t329 = icmp slt i64 %t328, 0
  br i1 %t329, label %then330, label %else331
then330:
  %t332 = load i64, ptr %v326
  %t333 = load i64, ptr %v319
  %t335 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t332, i64 %t333)
  %t334 = extractvalue { i64, i1 } %t335, 0
  %t336 = extractvalue { i64, i1 } %t335, 1
  br i1 %t336, label %szbad337, label %szok338
szbad337:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok338:
  store i64 %t334, ptr %v326
  br label %endif327
else331:
  br label %endif327
endif327:
  %t339 = load i64, ptr %v326
  ret i64 %t339
}
define %List @"nv.t_civil"(i64 %a0) {
entry:
  %v340 = alloca i64
  %v347 = alloca i64
  %v350 = alloca i64
  %v353 = alloca i64
  %v389 = alloca i64
  %v402 = alloca i64
  %v435 = alloca i64
  %v451 = alloca i64
  %v478 = alloca i64
  %v485 = alloca i64
  %v498 = alloca i64
  %v510 = alloca %List
  %v512 = alloca i64
  %v514 = alloca i64
  %v516 = alloca i64
  store i64 %a0, ptr %v340
  br label %start
start:
  %t341 = load i64, ptr %v340
  %t343 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t341, i64 719468)
  %t342 = extractvalue { i64, i1 } %t343, 0
  %t344 = extractvalue { i64, i1 } %t343, 1
  br i1 %t344, label %szbad345, label %szok346
szbad345:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok346:
  store i64 %t342, ptr %v347
  %t348 = load i64, ptr %v347
  %t349 = call i64 @"nv.t_div"(i64 %t348, i64 146097)
  store i64 %t349, ptr %v350
  %t351 = load i64, ptr %v347
  %t352 = call i64 @"nv.t_mod"(i64 %t351, i64 146097)
  store i64 %t352, ptr %v353
  %t354 = load i64, ptr %v353
  %t355 = load i64, ptr %v353
  %t357 = icmp eq i64 1460, 0
  br i1 %t357, label %div0358, label %divok359
div0358:
  call void @__niv_div0()
  unreachable
divok359:
  %t356 = sdiv i64 %t355, 1460
  %t361 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t354, i64 %t356)
  %t360 = extractvalue { i64, i1 } %t361, 0
  %t362 = extractvalue { i64, i1 } %t361, 1
  br i1 %t362, label %szbad363, label %szok364
szbad363:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok364:
  %t365 = load i64, ptr %v353
  %t367 = icmp eq i64 36524, 0
  br i1 %t367, label %div0368, label %divok369
div0368:
  call void @__niv_div0()
  unreachable
divok369:
  %t366 = sdiv i64 %t365, 36524
  %t371 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t360, i64 %t366)
  %t370 = extractvalue { i64, i1 } %t371, 0
  %t372 = extractvalue { i64, i1 } %t371, 1
  br i1 %t372, label %szbad373, label %szok374
szbad373:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok374:
  %t375 = load i64, ptr %v353
  %t377 = icmp eq i64 146096, 0
  br i1 %t377, label %div0378, label %divok379
div0378:
  call void @__niv_div0()
  unreachable
divok379:
  %t376 = sdiv i64 %t375, 146096
  %t381 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t370, i64 %t376)
  %t380 = extractvalue { i64, i1 } %t381, 0
  %t382 = extractvalue { i64, i1 } %t381, 1
  br i1 %t382, label %szbad383, label %szok384
szbad383:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok384:
  %t386 = icmp eq i64 365, 0
  br i1 %t386, label %div0387, label %divok388
div0387:
  call void @__niv_div0()
  unreachable
divok388:
  %t385 = sdiv i64 %t380, 365
  store i64 %t385, ptr %v389
  %t390 = load i64, ptr %v389
  %t391 = load i64, ptr %v350
  %t393 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t391, i64 400)
  %t392 = extractvalue { i64, i1 } %t393, 0
  %t394 = extractvalue { i64, i1 } %t393, 1
  br i1 %t394, label %szbad395, label %szok396
szbad395:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok396:
  %t398 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t390, i64 %t392)
  %t397 = extractvalue { i64, i1 } %t398, 0
  %t399 = extractvalue { i64, i1 } %t398, 1
  br i1 %t399, label %szbad400, label %szok401
szbad400:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok401:
  store i64 %t397, ptr %v402
  %t403 = load i64, ptr %v353
  %t404 = load i64, ptr %v389
  %t406 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 365, i64 %t404)
  %t405 = extractvalue { i64, i1 } %t406, 0
  %t407 = extractvalue { i64, i1 } %t406, 1
  br i1 %t407, label %szbad408, label %szok409
szbad408:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok409:
  %t410 = load i64, ptr %v389
  %t412 = icmp eq i64 4, 0
  br i1 %t412, label %div0413, label %divok414
div0413:
  call void @__niv_div0()
  unreachable
divok414:
  %t411 = sdiv i64 %t410, 4
  %t416 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t405, i64 %t411)
  %t415 = extractvalue { i64, i1 } %t416, 0
  %t417 = extractvalue { i64, i1 } %t416, 1
  br i1 %t417, label %szbad418, label %szok419
szbad418:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok419:
  %t420 = load i64, ptr %v389
  %t422 = icmp eq i64 100, 0
  br i1 %t422, label %div0423, label %divok424
div0423:
  call void @__niv_div0()
  unreachable
divok424:
  %t421 = sdiv i64 %t420, 100
  %t426 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t415, i64 %t421)
  %t425 = extractvalue { i64, i1 } %t426, 0
  %t427 = extractvalue { i64, i1 } %t426, 1
  br i1 %t427, label %szbad428, label %szok429
szbad428:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok429:
  %t431 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t403, i64 %t425)
  %t430 = extractvalue { i64, i1 } %t431, 0
  %t432 = extractvalue { i64, i1 } %t431, 1
  br i1 %t432, label %szbad433, label %szok434
szbad433:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok434:
  store i64 %t430, ptr %v435
  %t436 = load i64, ptr %v435
  %t438 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 5, i64 %t436)
  %t437 = extractvalue { i64, i1 } %t438, 0
  %t439 = extractvalue { i64, i1 } %t438, 1
  br i1 %t439, label %szbad440, label %szok441
szbad440:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok441:
  %t443 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t437, i64 2)
  %t442 = extractvalue { i64, i1 } %t443, 0
  %t444 = extractvalue { i64, i1 } %t443, 1
  br i1 %t444, label %szbad445, label %szok446
szbad445:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok446:
  %t448 = icmp eq i64 153, 0
  br i1 %t448, label %div0449, label %divok450
div0449:
  call void @__niv_div0()
  unreachable
divok450:
  %t447 = sdiv i64 %t442, 153
  store i64 %t447, ptr %v451
  %t452 = load i64, ptr %v435
  %t453 = load i64, ptr %v451
  %t455 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 153, i64 %t453)
  %t454 = extractvalue { i64, i1 } %t455, 0
  %t456 = extractvalue { i64, i1 } %t455, 1
  br i1 %t456, label %szbad457, label %szok458
szbad457:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok458:
  %t460 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t454, i64 2)
  %t459 = extractvalue { i64, i1 } %t460, 0
  %t461 = extractvalue { i64, i1 } %t460, 1
  br i1 %t461, label %szbad462, label %szok463
szbad462:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok463:
  %t465 = icmp eq i64 5, 0
  br i1 %t465, label %div0466, label %divok467
div0466:
  call void @__niv_div0()
  unreachable
divok467:
  %t464 = sdiv i64 %t459, 5
  %t469 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t452, i64 %t464)
  %t468 = extractvalue { i64, i1 } %t469, 0
  %t470 = extractvalue { i64, i1 } %t469, 1
  br i1 %t470, label %szbad471, label %szok472
szbad471:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok472:
  %t474 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t468, i64 1)
  %t473 = extractvalue { i64, i1 } %t474, 0
  %t475 = extractvalue { i64, i1 } %t474, 1
  br i1 %t475, label %szbad476, label %szok477
szbad476:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok477:
  store i64 %t473, ptr %v478
  %t479 = load i64, ptr %v451
  %t481 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t479, i64 9)
  %t480 = extractvalue { i64, i1 } %t481, 0
  %t482 = extractvalue { i64, i1 } %t481, 1
  br i1 %t482, label %szbad483, label %szok484
szbad483:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok484:
  store i64 %t480, ptr %v485
  %t487 = load i64, ptr %v451
  %t488 = icmp slt i64 %t487, 10
  br i1 %t488, label %then489, label %else490
then489:
  %t491 = load i64, ptr %v451
  %t493 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t491, i64 3)
  %t492 = extractvalue { i64, i1 } %t493, 0
  %t494 = extractvalue { i64, i1 } %t493, 1
  br i1 %t494, label %szbad495, label %szok496
szbad495:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok496:
  store i64 %t492, ptr %v485
  br label %endif486
else490:
  br label %endif486
endif486:
  %t497 = load i64, ptr %v402
  store i64 %t497, ptr %v498
  %t500 = load i64, ptr %v485
  %t501 = icmp sle i64 %t500, 2
  br i1 %t501, label %then502, label %else503
then502:
  %t504 = load i64, ptr %v402
  %t506 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t504, i64 1)
  %t505 = extractvalue { i64, i1 } %t506, 0
  %t507 = extractvalue { i64, i1 } %t506, 1
  br i1 %t507, label %szbad508, label %szok509
szbad508:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok509:
  store i64 %t505, ptr %v498
  br label %endif499
else503:
  br label %endif499
endif499:
  store %List zeroinitializer, ptr %v510
  %t511 = load i64, ptr %v498
  store i64 %t511, ptr %v512
  call void @__niv_push(ptr %v510, ptr %v512, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t513 = load i64, ptr %v485
  store i64 %t513, ptr %v514
  call void @__niv_push(ptr %v510, ptr %v514, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t515 = load i64, ptr %v478
  store i64 %t515, ptr %v516
  call void @__niv_push(ptr %v510, ptr %v516, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t517 = load %List, ptr %v510
  ret %List %t517
}
define i64 @"nv.t_days"(i64 %a0, i64 %a1, i64 %a2) {
entry:
  %v518 = alloca i64
  %v519 = alloca i64
  %v520 = alloca i64
  %v522 = alloca i64
  %v536 = alloca i64
  %v539 = alloca i64
  %v550 = alloca i64
  %v577 = alloca i64
  store i64 %a0, ptr %v518
  store i64 %a1, ptr %v519
  store i64 %a2, ptr %v520
  br label %start
start:
  %t521 = load i64, ptr %v518
  store i64 %t521, ptr %v522
  %t524 = load i64, ptr %v519
  %t525 = icmp sle i64 %t524, 2
  br i1 %t525, label %then526, label %else527
then526:
  %t528 = load i64, ptr %v518
  %t530 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t528, i64 1)
  %t529 = extractvalue { i64, i1 } %t530, 0
  %t531 = extractvalue { i64, i1 } %t530, 1
  br i1 %t531, label %szbad532, label %szok533
szbad532:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok533:
  store i64 %t529, ptr %v522
  br label %endif523
else527:
  br label %endif523
endif523:
  %t534 = load i64, ptr %v522
  %t535 = call i64 @"nv.t_div"(i64 %t534, i64 400)
  store i64 %t535, ptr %v536
  %t537 = load i64, ptr %v522
  %t538 = call i64 @"nv.t_mod"(i64 %t537, i64 400)
  store i64 %t538, ptr %v539
  %t540 = load i64, ptr %v519
  %t542 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t540, i64 9)
  %t541 = extractvalue { i64, i1 } %t542, 0
  %t543 = extractvalue { i64, i1 } %t542, 1
  br i1 %t543, label %szbad544, label %szok545
szbad544:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok545:
  %t547 = icmp eq i64 12, 0
  br i1 %t547, label %div0548, label %divok549
div0548:
  call void @__niv_div0()
  unreachable
divok549:
  %t546 = srem i64 %t541, 12
  store i64 %t546, ptr %v550
  %t551 = load i64, ptr %v550
  %t553 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 153, i64 %t551)
  %t552 = extractvalue { i64, i1 } %t553, 0
  %t554 = extractvalue { i64, i1 } %t553, 1
  br i1 %t554, label %szbad555, label %szok556
szbad555:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok556:
  %t558 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t552, i64 2)
  %t557 = extractvalue { i64, i1 } %t558, 0
  %t559 = extractvalue { i64, i1 } %t558, 1
  br i1 %t559, label %szbad560, label %szok561
szbad560:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok561:
  %t563 = icmp eq i64 5, 0
  br i1 %t563, label %div0564, label %divok565
div0564:
  call void @__niv_div0()
  unreachable
divok565:
  %t562 = sdiv i64 %t557, 5
  %t566 = load i64, ptr %v520
  %t568 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t562, i64 %t566)
  %t567 = extractvalue { i64, i1 } %t568, 0
  %t569 = extractvalue { i64, i1 } %t568, 1
  br i1 %t569, label %szbad570, label %szok571
szbad570:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok571:
  %t573 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t567, i64 1)
  %t572 = extractvalue { i64, i1 } %t573, 0
  %t574 = extractvalue { i64, i1 } %t573, 1
  br i1 %t574, label %szbad575, label %szok576
szbad575:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok576:
  store i64 %t572, ptr %v577
  %t578 = load i64, ptr %v536
  %t580 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t578, i64 146097)
  %t579 = extractvalue { i64, i1 } %t580, 0
  %t581 = extractvalue { i64, i1 } %t580, 1
  br i1 %t581, label %szbad582, label %szok583
szbad582:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok583:
  %t584 = load i64, ptr %v539
  %t586 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t584, i64 365)
  %t585 = extractvalue { i64, i1 } %t586, 0
  %t587 = extractvalue { i64, i1 } %t586, 1
  br i1 %t587, label %szbad588, label %szok589
szbad588:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok589:
  %t591 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t579, i64 %t585)
  %t590 = extractvalue { i64, i1 } %t591, 0
  %t592 = extractvalue { i64, i1 } %t591, 1
  br i1 %t592, label %szbad593, label %szok594
szbad593:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok594:
  %t595 = load i64, ptr %v539
  %t597 = icmp eq i64 4, 0
  br i1 %t597, label %div0598, label %divok599
div0598:
  call void @__niv_div0()
  unreachable
divok599:
  %t596 = sdiv i64 %t595, 4
  %t601 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t590, i64 %t596)
  %t600 = extractvalue { i64, i1 } %t601, 0
  %t602 = extractvalue { i64, i1 } %t601, 1
  br i1 %t602, label %szbad603, label %szok604
szbad603:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok604:
  %t605 = load i64, ptr %v539
  %t607 = icmp eq i64 100, 0
  br i1 %t607, label %div0608, label %divok609
div0608:
  call void @__niv_div0()
  unreachable
divok609:
  %t606 = sdiv i64 %t605, 100
  %t611 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t600, i64 %t606)
  %t610 = extractvalue { i64, i1 } %t611, 0
  %t612 = extractvalue { i64, i1 } %t611, 1
  br i1 %t612, label %szbad613, label %szok614
szbad613:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok614:
  %t615 = load i64, ptr %v577
  %t617 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t610, i64 %t615)
  %t616 = extractvalue { i64, i1 } %t617, 0
  %t618 = extractvalue { i64, i1 } %t617, 1
  br i1 %t618, label %szbad619, label %szok620
szbad619:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok620:
  %t622 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t616, i64 719468)
  %t621 = extractvalue { i64, i1 } %t622, 0
  %t623 = extractvalue { i64, i1 } %t622, 1
  br i1 %t623, label %szbad624, label %szok625
szbad624:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok625:
  ret i64 %t621
}
define %List @"nv.time_parts"(double %a0, double %a1) {
entry:
  %v626 = alloca double
  %v627 = alloca double
  %v635 = alloca i64
  %v638 = alloca i64
  %v641 = alloca i64
  %v644 = alloca %List
  %v645 = alloca %List
  %v653 = alloca i64
  %v661 = alloca i64
  %v669 = alloca i64
  %v675 = alloca i64
  %v685 = alloca i64
  %v691 = alloca i64
  %v699 = alloca i64
  store double %a0, ptr %v626
  store double %a1, ptr %v627
  br label %start
start:
  %t628 = load double, ptr %v626
  %t629 = load double, ptr %v627
  %t630 = call double @strtod(ptr @.s8, ptr null)
  %t631 = fmul double %t629, %t630
  %t632 = fadd double %t628, %t631
  %t633 = call double @llvm.floor.f64(double %t632)
  %t634 = call i64 @llvm.fptosi.sat.i64.f64(double %t633)
  store i64 %t634, ptr %v635
  %t636 = load i64, ptr %v635
  %t637 = call i64 @"nv.t_div"(i64 %t636, i64 86400)
  store i64 %t637, ptr %v638
  %t639 = load i64, ptr %v635
  %t640 = call i64 @"nv.t_mod"(i64 %t639, i64 86400)
  store i64 %t640, ptr %v641
  %t642 = load i64, ptr %v638
  %t643 = call %List @"nv.t_civil"(i64 %t642)
  store %List %t643, ptr %v644
  store %List zeroinitializer, ptr %v645
  %t646 = getelementptr %List, ptr %v644, i32 0, i32 0
  %t647 = load i64, ptr %t646
  %t648 = call i64 @__niv_idx(i64 %t647, i64 0, ptr @.s9)
  %t649 = getelementptr %List, ptr %v644, i32 0, i32 2
  %t650 = load ptr, ptr %t649
  %t651 = getelementptr i64, ptr %t650, i64 %t648
  %t652 = load i64, ptr %t651
  store i64 %t652, ptr %v653
  call void @__niv_push(ptr %v645, ptr %v653, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t654 = getelementptr %List, ptr %v644, i32 0, i32 0
  %t655 = load i64, ptr %t654
  %t656 = call i64 @__niv_idx(i64 %t655, i64 1, ptr @.s9)
  %t657 = getelementptr %List, ptr %v644, i32 0, i32 2
  %t658 = load ptr, ptr %t657
  %t659 = getelementptr i64, ptr %t658, i64 %t656
  %t660 = load i64, ptr %t659
  store i64 %t660, ptr %v661
  call void @__niv_push(ptr %v645, ptr %v661, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t662 = getelementptr %List, ptr %v644, i32 0, i32 0
  %t663 = load i64, ptr %t662
  %t664 = call i64 @__niv_idx(i64 %t663, i64 2, ptr @.s9)
  %t665 = getelementptr %List, ptr %v644, i32 0, i32 2
  %t666 = load ptr, ptr %t665
  %t667 = getelementptr i64, ptr %t666, i64 %t664
  %t668 = load i64, ptr %t667
  store i64 %t668, ptr %v669
  call void @__niv_push(ptr %v645, ptr %v669, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t670 = load i64, ptr %v641
  %t672 = icmp eq i64 3600, 0
  br i1 %t672, label %div0673, label %divok674
div0673:
  call void @__niv_div0()
  unreachable
divok674:
  %t671 = sdiv i64 %t670, 3600
  store i64 %t671, ptr %v675
  call void @__niv_push(ptr %v645, ptr %v675, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t676 = load i64, ptr %v641
  %t678 = icmp eq i64 3600, 0
  br i1 %t678, label %div0679, label %divok680
div0679:
  call void @__niv_div0()
  unreachable
divok680:
  %t677 = srem i64 %t676, 3600
  %t682 = icmp eq i64 60, 0
  br i1 %t682, label %div0683, label %divok684
div0683:
  call void @__niv_div0()
  unreachable
divok684:
  %t681 = sdiv i64 %t677, 60
  store i64 %t681, ptr %v685
  call void @__niv_push(ptr %v645, ptr %v685, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t686 = load i64, ptr %v641
  %t688 = icmp eq i64 60, 0
  br i1 %t688, label %div0689, label %divok690
div0689:
  call void @__niv_div0()
  unreachable
divok690:
  %t687 = srem i64 %t686, 60
  store i64 %t687, ptr %v691
  call void @__niv_push(ptr %v645, ptr %v691, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t692 = load i64, ptr %v638
  %t694 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t692, i64 3)
  %t693 = extractvalue { i64, i1 } %t694, 0
  %t695 = extractvalue { i64, i1 } %t694, 1
  br i1 %t695, label %szbad696, label %szok697
szbad696:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok697:
  %t698 = call i64 @"nv.t_mod"(i64 %t693, i64 7)
  store i64 %t698, ptr %v699
  call void @__niv_push(ptr %v645, ptr %v699, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t700 = load %List, ptr %v645
  ret %List %t700
}
define i64 @"nv.time_part"(double %a0, double %a1, i64 %a2) {
entry:
  %v701 = alloca double
  %v702 = alloca double
  %v703 = alloca i64
  %v707 = alloca %List
  store double %a0, ptr %v701
  store double %a1, ptr %v702
  store i64 %a2, ptr %v703
  br label %start
start:
  %t704 = load double, ptr %v701
  %t705 = load double, ptr %v702
  %t706 = call %List @"nv.time_parts"(double %t704, double %t705)
  store %List %t706, ptr %v707
  %t708 = load i64, ptr %v703
  %t709 = getelementptr %List, ptr %v707, i32 0, i32 0
  %t710 = load i64, ptr %t709
  %t711 = call i64 @__niv_idx(i64 %t710, i64 %t708, ptr @.s10)
  %t712 = getelementptr %List, ptr %v707, i32 0, i32 2
  %t713 = load ptr, ptr %t712
  %t714 = getelementptr i64, ptr %t713, i64 %t711
  %t715 = load i64, ptr %t714
  ret i64 %t715
}
define i64 @"nv.time_weekday"(double %a0, double %a1) {
entry:
  %v716 = alloca double
  %v717 = alloca double
  %v721 = alloca %List
  store double %a0, ptr %v716
  store double %a1, ptr %v717
  br label %start
start:
  %t718 = load double, ptr %v716
  %t719 = load double, ptr %v717
  %t720 = call %List @"nv.time_parts"(double %t718, double %t719)
  store %List %t720, ptr %v721
  %t722 = getelementptr %List, ptr %v721, i32 0, i32 0
  %t723 = load i64, ptr %t722
  %t724 = call i64 @__niv_idx(i64 %t723, i64 6, ptr @.s10)
  %t725 = getelementptr %List, ptr %v721, i32 0, i32 2
  %t726 = load ptr, ptr %t725
  %t727 = getelementptr i64, ptr %t726, i64 %t724
  %t728 = load i64, ptr %t727
  %t730 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t728, i64 1)
  %t729 = extractvalue { i64, i1 } %t730, 0
  %t731 = extractvalue { i64, i1 } %t730, 1
  br i1 %t731, label %szbad732, label %szok733
szbad732:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok733:
  ret i64 %t729
}
define ptr @"nv.t_pad"(i64 %a0, i64 %a1) {
entry:
  %v734 = alloca i64
  %v735 = alloca i64
  %v738 = alloca ptr
  store i64 %a0, ptr %v734
  store i64 %a1, ptr %v735
  br label %start
start:
  %t736 = load i64, ptr %v734
  %t737 = call ptr @__niv_int_str(i64 %t736)
  store ptr %t737, ptr %v738
  br label %head739
head739:
  %t742 = load ptr, ptr %v738
  %t743 = call i64 @__niv_ulen(ptr %t742)
  %t744 = load i64, ptr %v735
  %t745 = icmp slt i64 %t743, %t744
  br i1 %t745, label %body740, label %done741
body740:
  %t746 = load ptr, ptr %v738
  %t747 = call ptr @__niv_cat(ptr @.s11, ptr %t746)
  store ptr %t747, ptr %v738
  br label %head739
done741:
  %t748 = load ptr, ptr %v738
  ret ptr %t748
}
define i1 @"nv.t_at"(%List %a0, i64 %a1, ptr %a2) {
entry:
  %v749 = alloca %List
  %v750 = alloca i64
  %v751 = alloca ptr
  %v753 = alloca %List
  %v755 = alloca %List
  %v772 = alloca i64
  %v773 = alloca i64
  store %List %a0, ptr %v749
  store i64 %a1, ptr %v750
  store ptr %a2, ptr %v751
  br label %start
start:
  %t752 = load ptr, ptr %v751
  call void @nv_chars(ptr %v753, ptr %t752)
  %t754 = load %List, ptr %v753
  store %List %t754, ptr %v755
  %t757 = load i64, ptr %v750
  %t758 = load %List, ptr %v755
  %t759 = extractvalue %List %t758, 0
  %t761 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t757, i64 %t759)
  %t760 = extractvalue { i64, i1 } %t761, 0
  %t762 = extractvalue { i64, i1 } %t761, 1
  br i1 %t762, label %szbad763, label %szok764
szbad763:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok764:
  %t765 = load %List, ptr %v749
  %t766 = extractvalue %List %t765, 0
  %t767 = icmp sgt i64 %t760, %t766
  br i1 %t767, label %then768, label %else769
then768:
  ret i1 false
else769:
  br label %endif756
endif756:
  %t770 = load %List, ptr %v755
  %t771 = extractvalue %List %t770, 0
  store i64 0, ptr %v772
  store i64 %t771, ptr %v773
  br label %chead774
chead774:
  %t778 = load i64, ptr %v772
  %t779 = load i64, ptr %v773
  %t780 = icmp slt i64 %t778, %t779
  br i1 %t780, label %cbody775, label %cdone777
cbody775:
  %t782 = load i64, ptr %v750
  %t783 = load i64, ptr %v772
  %t785 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t782, i64 %t783)
  %t784 = extractvalue { i64, i1 } %t785, 0
  %t786 = extractvalue { i64, i1 } %t785, 1
  br i1 %t786, label %szbad787, label %szok788
szbad787:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok788:
  %t789 = getelementptr %List, ptr %v749, i32 0, i32 0
  %t790 = load i64, ptr %t789
  %t791 = call i64 @__niv_idx(i64 %t790, i64 %t784, ptr @.s4)
  %t792 = getelementptr %List, ptr %v749, i32 0, i32 2
  %t793 = load ptr, ptr %t792
  %t794 = getelementptr i32, ptr %t793, i64 %t791
  %t795 = load i32, ptr %t794
  %t796 = load i64, ptr %v772
  %t797 = getelementptr %List, ptr %v755, i32 0, i32 0
  %t798 = load i64, ptr %t797
  %t799 = call i64 @__niv_idx(i64 %t798, i64 %t796, ptr @.s12)
  %t800 = getelementptr %List, ptr %v755, i32 0, i32 2
  %t801 = load ptr, ptr %t800
  %t802 = getelementptr i32, ptr %t801, i64 %t799
  %t803 = load i32, ptr %t802
  %t804 = icmp ne i32 %t795, %t803
  br i1 %t804, label %then805, label %else806
then805:
  ret i1 false
else806:
  br label %endif781
endif781:
  br label %cstep776
cstep776:
  %t807 = load i64, ptr %v772
  %t808 = add i64 %t807, 1
  store i64 %t808, ptr %v772
  br label %chead774
cdone777:
  ret i1 true
}
define ptr @"nv.time_format"(double %a0, ptr %a1, double %a2) {
entry:
  %v809 = alloca double
  %v810 = alloca ptr
  %v811 = alloca double
  %v812 = alloca %List
  %v813 = alloca ptr
  %v814 = alloca ptr
  %v815 = alloca ptr
  %v816 = alloca ptr
  %v817 = alloca ptr
  %v818 = alloca ptr
  %v819 = alloca ptr
  %v820 = alloca ptr
  %v821 = alloca ptr
  %v822 = alloca ptr
  %v823 = alloca ptr
  %v824 = alloca ptr
  %v826 = alloca %List
  %v827 = alloca %List
  %v828 = alloca ptr
  %v829 = alloca ptr
  %v830 = alloca ptr
  %v831 = alloca ptr
  %v832 = alloca ptr
  %v833 = alloca ptr
  %v834 = alloca ptr
  %v836 = alloca %List
  %v837 = alloca %List
  %v838 = alloca ptr
  %v839 = alloca ptr
  %v840 = alloca ptr
  %v841 = alloca ptr
  %v842 = alloca ptr
  %v843 = alloca ptr
  %v844 = alloca ptr
  %v845 = alloca ptr
  %v846 = alloca ptr
  %v847 = alloca ptr
  %v848 = alloca ptr
  %v849 = alloca ptr
  %v850 = alloca ptr
  %v852 = alloca %List
  %v856 = alloca %List
  %v868 = alloca i64
  %v875 = alloca %List
  %v877 = alloca %List
  %v878 = alloca ptr
  %v879 = alloca i64
  %v912 = alloca i1
  %v948 = alloca ptr
  %v952 = alloca i64
  %v961 = alloca ptr
  %v966 = alloca i1
  store double %a0, ptr %v809
  store ptr %a1, ptr %v810
  store double %a2, ptr %v811
  br label %start
start:
  store %List zeroinitializer, ptr %v812
  store ptr @.s13, ptr %v813
  call void @__niv_push(ptr %v812, ptr %v813, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s14, ptr %v814
  call void @__niv_push(ptr %v812, ptr %v814, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s15, ptr %v815
  call void @__niv_push(ptr %v812, ptr %v815, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s16, ptr %v816
  call void @__niv_push(ptr %v812, ptr %v816, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s17, ptr %v817
  call void @__niv_push(ptr %v812, ptr %v817, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s18, ptr %v818
  call void @__niv_push(ptr %v812, ptr %v818, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s19, ptr %v819
  call void @__niv_push(ptr %v812, ptr %v819, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s20, ptr %v820
  call void @__niv_push(ptr %v812, ptr %v820, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s21, ptr %v821
  call void @__niv_push(ptr %v812, ptr %v821, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s22, ptr %v822
  call void @__niv_push(ptr %v812, ptr %v822, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s23, ptr %v823
  call void @__niv_push(ptr %v812, ptr %v823, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s24, ptr %v824
  call void @__niv_push(ptr %v812, ptr %v824, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t825 = load %List, ptr %v812
  store %List %t825, ptr %v826
  store %List zeroinitializer, ptr %v827
  store ptr @.s25, ptr %v828
  call void @__niv_push(ptr %v827, ptr %v828, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s26, ptr %v829
  call void @__niv_push(ptr %v827, ptr %v829, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s27, ptr %v830
  call void @__niv_push(ptr %v827, ptr %v830, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s28, ptr %v831
  call void @__niv_push(ptr %v827, ptr %v831, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s29, ptr %v832
  call void @__niv_push(ptr %v827, ptr %v832, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s30, ptr %v833
  call void @__niv_push(ptr %v827, ptr %v833, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s31, ptr %v834
  call void @__niv_push(ptr %v827, ptr %v834, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t835 = load %List, ptr %v827
  store %List %t835, ptr %v836
  store %List zeroinitializer, ptr %v837
  store ptr @.s32, ptr %v838
  call void @__niv_push(ptr %v837, ptr %v838, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s33, ptr %v839
  call void @__niv_push(ptr %v837, ptr %v839, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s34, ptr %v840
  call void @__niv_push(ptr %v837, ptr %v840, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s35, ptr %v841
  call void @__niv_push(ptr %v837, ptr %v841, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s36, ptr %v842
  call void @__niv_push(ptr %v837, ptr %v842, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s37, ptr %v843
  call void @__niv_push(ptr %v837, ptr %v843, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s38, ptr %v844
  call void @__niv_push(ptr %v837, ptr %v844, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s39, ptr %v845
  call void @__niv_push(ptr %v837, ptr %v845, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s40, ptr %v846
  call void @__niv_push(ptr %v837, ptr %v846, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s41, ptr %v847
  call void @__niv_push(ptr %v837, ptr %v847, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s42, ptr %v848
  call void @__niv_push(ptr %v837, ptr %v848, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s43, ptr %v849
  call void @__niv_push(ptr %v837, ptr %v849, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s44, ptr %v850
  call void @__niv_push(ptr %v837, ptr %v850, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t851 = load %List, ptr %v837
  store %List %t851, ptr %v852
  %t853 = load double, ptr %v809
  %t854 = load double, ptr %v811
  %t855 = call %List @"nv.time_parts"(double %t853, double %t854)
  store %List %t855, ptr %v856
  %t857 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t858 = load i64, ptr %t857
  %t859 = call i64 @__niv_idx(i64 %t858, i64 3, ptr @.s10)
  %t860 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t861 = load ptr, ptr %t860
  %t862 = getelementptr i64, ptr %t861, i64 %t859
  %t863 = load i64, ptr %t862
  %t865 = icmp eq i64 12, 0
  br i1 %t865, label %div0866, label %divok867
div0866:
  call void @__niv_div0()
  unreachable
divok867:
  %t864 = srem i64 %t863, 12
  store i64 %t864, ptr %v868
  %t870 = load i64, ptr %v868
  %t871 = icmp eq i64 %t870, 0
  br i1 %t871, label %then872, label %else873
then872:
  store i64 12, ptr %v868
  br label %endif869
else873:
  br label %endif869
endif869:
  %t874 = load ptr, ptr %v810
  call void @nv_chars(ptr %v875, ptr %t874)
  %t876 = load %List, ptr %v875
  store %List %t876, ptr %v877
  store ptr @.s2, ptr %v878
  store i64 0, ptr %v879
  br label %head880
head880:
  %t883 = load i64, ptr %v879
  %t884 = load %List, ptr %v877
  %t885 = extractvalue %List %t884, 0
  %t886 = icmp slt i64 %t883, %t885
  br i1 %t886, label %body881, label %done882
body881:
  %t888 = load i64, ptr %v879
  %t889 = getelementptr %List, ptr %v877, i32 0, i32 0
  %t890 = load i64, ptr %t889
  %t891 = call i64 @__niv_idx(i64 %t890, i64 %t888, ptr @.s9)
  %t892 = getelementptr %List, ptr %v877, i32 0, i32 2
  %t893 = load ptr, ptr %t892
  %t894 = getelementptr i32, ptr %t893, i64 %t891
  %t895 = load i32, ptr %t894
  %t896 = icmp eq i32 %t895, 91
  br i1 %t896, label %then897, label %else898
then897:
  %t899 = load i64, ptr %v879
  %t901 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t899, i64 1)
  %t900 = extractvalue { i64, i1 } %t901, 0
  %t902 = extractvalue { i64, i1 } %t901, 1
  br i1 %t902, label %szbad903, label %szok904
szbad903:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok904:
  store i64 %t900, ptr %v879
  br label %head905
head905:
  %t908 = load i64, ptr %v879
  %t909 = load %List, ptr %v877
  %t910 = extractvalue %List %t909, 0
  %t911 = icmp slt i64 %t908, %t910
  store i1 %t911, ptr %v912
  br i1 %t911, label %rhs913, label %done914
rhs913:
  %t915 = load i64, ptr %v879
  %t916 = getelementptr %List, ptr %v877, i32 0, i32 0
  %t917 = load i64, ptr %t916
  %t918 = call i64 @__niv_idx(i64 %t917, i64 %t915, ptr @.s9)
  %t919 = getelementptr %List, ptr %v877, i32 0, i32 2
  %t920 = load ptr, ptr %t919
  %t921 = getelementptr i32, ptr %t920, i64 %t918
  %t922 = load i32, ptr %t921
  %t923 = icmp ne i32 %t922, 93
  store i1 %t923, ptr %v912
  br label %done914
done914:
  %t924 = load i1, ptr %v912
  br i1 %t924, label %body906, label %done907
body906:
  %t925 = load ptr, ptr %v878
  %t926 = load i64, ptr %v879
  %t927 = getelementptr %List, ptr %v877, i32 0, i32 0
  %t928 = load i64, ptr %t927
  %t929 = call i64 @__niv_idx(i64 %t928, i64 %t926, ptr @.s9)
  %t930 = getelementptr %List, ptr %v877, i32 0, i32 2
  %t931 = load ptr, ptr %t930
  %t932 = getelementptr i32, ptr %t931, i64 %t929
  %t933 = load i32, ptr %t932
  %t934 = call ptr @nv_chr_str(i32 %t933)
  %t935 = call ptr @__niv_cat(ptr %t925, ptr %t934)
  store ptr %t935, ptr %v878
  %t936 = load i64, ptr %v879
  %t938 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t936, i64 1)
  %t937 = extractvalue { i64, i1 } %t938, 0
  %t939 = extractvalue { i64, i1 } %t938, 1
  br i1 %t939, label %szbad940, label %szok941
szbad940:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok941:
  store i64 %t937, ptr %v879
  br label %head905
done907:
  %t942 = load i64, ptr %v879
  %t944 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t942, i64 1)
  %t943 = extractvalue { i64, i1 } %t944, 0
  %t945 = extractvalue { i64, i1 } %t944, 1
  br i1 %t945, label %szbad946, label %szok947
szbad946:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok947:
  store i64 %t943, ptr %v879
  br label %endif887
else898:
  store ptr @.s2, ptr %v948
  %t949 = load %List, ptr %v852
  %t950 = extractvalue %List %t949, 0
  %t951 = extractvalue %List %t949, 2
  store i64 0, ptr %v952
  br label %fhead953
fhead953:
  %t957 = load i64, ptr %v952
  %t958 = icmp slt i64 %t957, %t950
  br i1 %t958, label %fbody954, label %fdone956
fbody954:
  %t959 = getelementptr ptr, ptr %t951, i64 %t957
  %t960 = load ptr, ptr %t959
  store ptr %t960, ptr %v961
  %t963 = load ptr, ptr %v948
  %t965 = call i32 @strcmp(ptr %t963, ptr @.s2)
  %t964 = icmp eq i32 %t965, 0
  store i1 %t964, ptr %v966
  br i1 %t964, label %rhs967, label %done968
rhs967:
  %t969 = load %List, ptr %v877
  %t970 = load i64, ptr %v879
  %t971 = load ptr, ptr %v961
  %t972 = call i1 @"nv.t_at"(%List %t969, i64 %t970, ptr %t971)
  store i1 %t972, ptr %v966
  br label %done968
done968:
  %t973 = load i1, ptr %v966
  br i1 %t973, label %then974, label %else975
then974:
  %t976 = load ptr, ptr %v961
  store ptr %t976, ptr %v948
  br label %endif962
else975:
  br label %endif962
endif962:
  br label %fstep955
fstep955:
  %t977 = load i64, ptr %v952
  %t978 = add i64 %t977, 1
  store i64 %t978, ptr %v952
  br label %fhead953
fdone956:
  %t980 = load ptr, ptr %v948
  %t982 = call i32 @strcmp(ptr %t980, ptr @.s2)
  %t981 = icmp eq i32 %t982, 0
  br i1 %t981, label %then983, label %else984
then983:
  %t985 = load ptr, ptr %v878
  %t986 = load i64, ptr %v879
  %t987 = getelementptr %List, ptr %v877, i32 0, i32 0
  %t988 = load i64, ptr %t987
  %t989 = call i64 @__niv_idx(i64 %t988, i64 %t986, ptr @.s9)
  %t990 = getelementptr %List, ptr %v877, i32 0, i32 2
  %t991 = load ptr, ptr %t990
  %t992 = getelementptr i32, ptr %t991, i64 %t989
  %t993 = load i32, ptr %t992
  %t994 = call ptr @nv_chr_str(i32 %t993)
  %t995 = call ptr @__niv_cat(ptr %t985, ptr %t994)
  store ptr %t995, ptr %v878
  %t996 = load i64, ptr %v879
  %t998 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t996, i64 1)
  %t997 = extractvalue { i64, i1 } %t998, 0
  %t999 = extractvalue { i64, i1 } %t998, 1
  br i1 %t999, label %szbad1000, label %szok1001
szbad1000:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1001:
  store i64 %t997, ptr %v879
  br label %endif979
else984:
  %t1002 = load i64, ptr %v879
  %t1003 = load ptr, ptr %v948
  %t1004 = call i64 @__niv_ulen(ptr %t1003)
  %t1006 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1002, i64 %t1004)
  %t1005 = extractvalue { i64, i1 } %t1006, 0
  %t1007 = extractvalue { i64, i1 } %t1006, 1
  br i1 %t1007, label %szbad1008, label %szok1009
szbad1008:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1009:
  store i64 %t1005, ptr %v879
  %t1011 = load ptr, ptr %v948
  %t1013 = call i32 @strcmp(ptr %t1011, ptr @.s32)
  %t1012 = icmp eq i32 %t1013, 0
  br i1 %t1012, label %then1014, label %else1015
then1014:
  %t1016 = load ptr, ptr %v878
  %t1017 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1018 = load i64, ptr %t1017
  %t1019 = call i64 @__niv_idx(i64 %t1018, i64 0, ptr @.s10)
  %t1020 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1021 = load ptr, ptr %t1020
  %t1022 = getelementptr i64, ptr %t1021, i64 %t1019
  %t1023 = load i64, ptr %t1022
  %t1024 = call ptr @"nv.t_pad"(i64 %t1023, i64 4)
  %t1025 = call ptr @__niv_cat(ptr %t1016, ptr %t1024)
  store ptr %t1025, ptr %v878
  br label %endif1010
else1015:
  br label %endif1010
endif1010:
  %t1027 = load ptr, ptr %v948
  %t1029 = call i32 @strcmp(ptr %t1027, ptr @.s37)
  %t1028 = icmp eq i32 %t1029, 0
  br i1 %t1028, label %then1030, label %else1031
then1030:
  %t1032 = load ptr, ptr %v878
  %t1033 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1034 = load i64, ptr %t1033
  %t1035 = call i64 @__niv_idx(i64 %t1034, i64 0, ptr @.s10)
  %t1036 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1037 = load ptr, ptr %t1036
  %t1038 = getelementptr i64, ptr %t1037, i64 %t1035
  %t1039 = load i64, ptr %t1038
  %t1040 = call i64 @"nv.t_mod"(i64 %t1039, i64 100)
  %t1041 = call ptr @"nv.t_pad"(i64 %t1040, i64 2)
  %t1042 = call ptr @__niv_cat(ptr %t1032, ptr %t1041)
  store ptr %t1042, ptr %v878
  br label %endif1026
else1031:
  br label %endif1026
endif1026:
  %t1044 = load ptr, ptr %v948
  %t1046 = call i32 @strcmp(ptr %t1044, ptr @.s33)
  %t1045 = icmp eq i32 %t1046, 0
  br i1 %t1045, label %then1047, label %else1048
then1047:
  %t1049 = load ptr, ptr %v878
  %t1050 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1051 = load i64, ptr %t1050
  %t1052 = call i64 @__niv_idx(i64 %t1051, i64 1, ptr @.s10)
  %t1053 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1054 = load ptr, ptr %t1053
  %t1055 = getelementptr i64, ptr %t1054, i64 %t1052
  %t1056 = load i64, ptr %t1055
  %t1058 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1056, i64 1)
  %t1057 = extractvalue { i64, i1 } %t1058, 0
  %t1059 = extractvalue { i64, i1 } %t1058, 1
  br i1 %t1059, label %szbad1060, label %szok1061
szbad1060:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1061:
  %t1062 = getelementptr %List, ptr %v826, i32 0, i32 0
  %t1063 = load i64, ptr %t1062
  %t1064 = call i64 @__niv_idx(i64 %t1063, i64 %t1057, ptr @.s45)
  %t1065 = getelementptr %List, ptr %v826, i32 0, i32 2
  %t1066 = load ptr, ptr %t1065
  %t1067 = getelementptr ptr, ptr %t1066, i64 %t1064
  %t1068 = load ptr, ptr %t1067
  %t1069 = call ptr @__niv_cat(ptr %t1049, ptr %t1068)
  store ptr %t1069, ptr %v878
  br label %endif1043
else1048:
  br label %endif1043
endif1043:
  %t1071 = load ptr, ptr %v948
  %t1073 = call i32 @strcmp(ptr %t1071, ptr @.s35)
  %t1072 = icmp eq i32 %t1073, 0
  br i1 %t1072, label %then1074, label %else1075
then1074:
  %t1076 = load ptr, ptr %v878
  %t1077 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1078 = load i64, ptr %t1077
  %t1079 = call i64 @__niv_idx(i64 %t1078, i64 1, ptr @.s10)
  %t1080 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1081 = load ptr, ptr %t1080
  %t1082 = getelementptr i64, ptr %t1081, i64 %t1079
  %t1083 = load i64, ptr %t1082
  %t1085 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1083, i64 1)
  %t1084 = extractvalue { i64, i1 } %t1085, 0
  %t1086 = extractvalue { i64, i1 } %t1085, 1
  br i1 %t1086, label %szbad1087, label %szok1088
szbad1087:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1088:
  %t1089 = getelementptr %List, ptr %v826, i32 0, i32 0
  %t1090 = load i64, ptr %t1089
  %t1091 = call i64 @__niv_idx(i64 %t1090, i64 %t1084, ptr @.s45)
  %t1092 = getelementptr %List, ptr %v826, i32 0, i32 2
  %t1093 = load ptr, ptr %t1092
  %t1094 = getelementptr ptr, ptr %t1093, i64 %t1091
  %t1095 = load ptr, ptr %t1094
  %t1096 = call ptr @nv_slice(ptr %t1095, i64 0, i64 3)
  %t1097 = call ptr @__niv_cat(ptr %t1076, ptr %t1096)
  store ptr %t1097, ptr %v878
  br label %endif1070
else1075:
  br label %endif1070
endif1070:
  %t1099 = load ptr, ptr %v948
  %t1101 = call i32 @strcmp(ptr %t1099, ptr @.s38)
  %t1100 = icmp eq i32 %t1101, 0
  br i1 %t1100, label %then1102, label %else1103
then1102:
  %t1104 = load ptr, ptr %v878
  %t1105 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1106 = load i64, ptr %t1105
  %t1107 = call i64 @__niv_idx(i64 %t1106, i64 1, ptr @.s10)
  %t1108 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1109 = load ptr, ptr %t1108
  %t1110 = getelementptr i64, ptr %t1109, i64 %t1107
  %t1111 = load i64, ptr %t1110
  %t1112 = call ptr @"nv.t_pad"(i64 %t1111, i64 2)
  %t1113 = call ptr @__niv_cat(ptr %t1104, ptr %t1112)
  store ptr %t1113, ptr %v878
  br label %endif1098
else1103:
  br label %endif1098
endif1098:
  %t1115 = load ptr, ptr %v948
  %t1117 = call i32 @strcmp(ptr %t1115, ptr @.s39)
  %t1116 = icmp eq i32 %t1117, 0
  br i1 %t1116, label %then1118, label %else1119
then1118:
  %t1120 = load ptr, ptr %v878
  %t1121 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1122 = load i64, ptr %t1121
  %t1123 = call i64 @__niv_idx(i64 %t1122, i64 2, ptr @.s10)
  %t1124 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1125 = load ptr, ptr %t1124
  %t1126 = getelementptr i64, ptr %t1125, i64 %t1123
  %t1127 = load i64, ptr %t1126
  %t1128 = call ptr @"nv.t_pad"(i64 %t1127, i64 2)
  %t1129 = call ptr @__niv_cat(ptr %t1120, ptr %t1128)
  store ptr %t1129, ptr %v878
  br label %endif1114
else1119:
  br label %endif1114
endif1114:
  %t1131 = load ptr, ptr %v948
  %t1133 = call i32 @strcmp(ptr %t1131, ptr @.s34)
  %t1132 = icmp eq i32 %t1133, 0
  br i1 %t1132, label %then1134, label %else1135
then1134:
  %t1136 = load ptr, ptr %v878
  %t1137 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1138 = load i64, ptr %t1137
  %t1139 = call i64 @__niv_idx(i64 %t1138, i64 6, ptr @.s10)
  %t1140 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1141 = load ptr, ptr %t1140
  %t1142 = getelementptr i64, ptr %t1141, i64 %t1139
  %t1143 = load i64, ptr %t1142
  %t1144 = getelementptr %List, ptr %v836, i32 0, i32 0
  %t1145 = load i64, ptr %t1144
  %t1146 = call i64 @__niv_idx(i64 %t1145, i64 %t1143, ptr @.s46)
  %t1147 = getelementptr %List, ptr %v836, i32 0, i32 2
  %t1148 = load ptr, ptr %t1147
  %t1149 = getelementptr ptr, ptr %t1148, i64 %t1146
  %t1150 = load ptr, ptr %t1149
  %t1151 = call ptr @__niv_cat(ptr %t1136, ptr %t1150)
  store ptr %t1151, ptr %v878
  br label %endif1130
else1135:
  br label %endif1130
endif1130:
  %t1153 = load ptr, ptr %v948
  %t1155 = call i32 @strcmp(ptr %t1153, ptr @.s36)
  %t1154 = icmp eq i32 %t1155, 0
  br i1 %t1154, label %then1156, label %else1157
then1156:
  %t1158 = load ptr, ptr %v878
  %t1159 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1160 = load i64, ptr %t1159
  %t1161 = call i64 @__niv_idx(i64 %t1160, i64 6, ptr @.s10)
  %t1162 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1163 = load ptr, ptr %t1162
  %t1164 = getelementptr i64, ptr %t1163, i64 %t1161
  %t1165 = load i64, ptr %t1164
  %t1166 = getelementptr %List, ptr %v836, i32 0, i32 0
  %t1167 = load i64, ptr %t1166
  %t1168 = call i64 @__niv_idx(i64 %t1167, i64 %t1165, ptr @.s46)
  %t1169 = getelementptr %List, ptr %v836, i32 0, i32 2
  %t1170 = load ptr, ptr %t1169
  %t1171 = getelementptr ptr, ptr %t1170, i64 %t1168
  %t1172 = load ptr, ptr %t1171
  %t1173 = call ptr @nv_slice(ptr %t1172, i64 0, i64 3)
  %t1174 = call ptr @__niv_cat(ptr %t1158, ptr %t1173)
  store ptr %t1174, ptr %v878
  br label %endif1152
else1157:
  br label %endif1152
endif1152:
  %t1176 = load ptr, ptr %v948
  %t1178 = call i32 @strcmp(ptr %t1176, ptr @.s40)
  %t1177 = icmp eq i32 %t1178, 0
  br i1 %t1177, label %then1179, label %else1180
then1179:
  %t1181 = load ptr, ptr %v878
  %t1182 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1183 = load i64, ptr %t1182
  %t1184 = call i64 @__niv_idx(i64 %t1183, i64 3, ptr @.s10)
  %t1185 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1186 = load ptr, ptr %t1185
  %t1187 = getelementptr i64, ptr %t1186, i64 %t1184
  %t1188 = load i64, ptr %t1187
  %t1189 = call ptr @"nv.t_pad"(i64 %t1188, i64 2)
  %t1190 = call ptr @__niv_cat(ptr %t1181, ptr %t1189)
  store ptr %t1190, ptr %v878
  br label %endif1175
else1180:
  br label %endif1175
endif1175:
  %t1192 = load ptr, ptr %v948
  %t1194 = call i32 @strcmp(ptr %t1192, ptr @.s41)
  %t1193 = icmp eq i32 %t1194, 0
  br i1 %t1193, label %then1195, label %else1196
then1195:
  %t1197 = load ptr, ptr %v878
  %t1198 = load i64, ptr %v868
  %t1199 = call ptr @"nv.t_pad"(i64 %t1198, i64 2)
  %t1200 = call ptr @__niv_cat(ptr %t1197, ptr %t1199)
  store ptr %t1200, ptr %v878
  br label %endif1191
else1196:
  br label %endif1191
endif1191:
  %t1202 = load ptr, ptr %v948
  %t1204 = call i32 @strcmp(ptr %t1202, ptr @.s42)
  %t1203 = icmp eq i32 %t1204, 0
  br i1 %t1203, label %then1205, label %else1206
then1205:
  %t1207 = load ptr, ptr %v878
  %t1208 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1209 = load i64, ptr %t1208
  %t1210 = call i64 @__niv_idx(i64 %t1209, i64 4, ptr @.s10)
  %t1211 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1212 = load ptr, ptr %t1211
  %t1213 = getelementptr i64, ptr %t1212, i64 %t1210
  %t1214 = load i64, ptr %t1213
  %t1215 = call ptr @"nv.t_pad"(i64 %t1214, i64 2)
  %t1216 = call ptr @__niv_cat(ptr %t1207, ptr %t1215)
  store ptr %t1216, ptr %v878
  br label %endif1201
else1206:
  br label %endif1201
endif1201:
  %t1218 = load ptr, ptr %v948
  %t1220 = call i32 @strcmp(ptr %t1218, ptr @.s43)
  %t1219 = icmp eq i32 %t1220, 0
  br i1 %t1219, label %then1221, label %else1222
then1221:
  %t1223 = load ptr, ptr %v878
  %t1224 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1225 = load i64, ptr %t1224
  %t1226 = call i64 @__niv_idx(i64 %t1225, i64 5, ptr @.s10)
  %t1227 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1228 = load ptr, ptr %t1227
  %t1229 = getelementptr i64, ptr %t1228, i64 %t1226
  %t1230 = load i64, ptr %t1229
  %t1231 = call ptr @"nv.t_pad"(i64 %t1230, i64 2)
  %t1232 = call ptr @__niv_cat(ptr %t1223, ptr %t1231)
  store ptr %t1232, ptr %v878
  br label %endif1217
else1222:
  br label %endif1217
endif1217:
  %t1234 = load ptr, ptr %v948
  %t1236 = call i32 @strcmp(ptr %t1234, ptr @.s44)
  %t1235 = icmp eq i32 %t1236, 0
  br i1 %t1235, label %then1237, label %else1238
then1237:
  %t1240 = getelementptr %List, ptr %v856, i32 0, i32 0
  %t1241 = load i64, ptr %t1240
  %t1242 = call i64 @__niv_idx(i64 %t1241, i64 3, ptr @.s10)
  %t1243 = getelementptr %List, ptr %v856, i32 0, i32 2
  %t1244 = load ptr, ptr %t1243
  %t1245 = getelementptr i64, ptr %t1244, i64 %t1242
  %t1246 = load i64, ptr %t1245
  %t1247 = icmp slt i64 %t1246, 12
  br i1 %t1247, label %then1248, label %else1249
then1248:
  %t1250 = load ptr, ptr %v878
  %t1251 = call ptr @__niv_cat(ptr %t1250, ptr @.s47)
  store ptr %t1251, ptr %v878
  br label %endif1239
else1249:
  %t1252 = load ptr, ptr %v878
  %t1253 = call ptr @__niv_cat(ptr %t1252, ptr @.s48)
  store ptr %t1253, ptr %v878
  br label %endif1239
endif1239:
  br label %endif1233
else1238:
  br label %endif1233
endif1233:
  br label %endif979
endif979:
  br label %endif887
endif887:
  br label %head880
done882:
  %t1254 = load ptr, ptr %v878
  ret ptr %t1254
}
define { i8, double, ptr } @"nv.time_try_make"(i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4, i64 %a5) {
entry:
  %v1255 = alloca i64
  %v1256 = alloca i64
  %v1257 = alloca i64
  %v1258 = alloca i64
  %v1259 = alloca i64
  %v1260 = alloca i64
  %v1264 = alloca i1
  %v1284 = alloca i1
  %v1294 = alloca i1
  %v1304 = alloca i1
  %v1305 = alloca %List
  %v1306 = alloca i64
  %v1307 = alloca i64
  %v1308 = alloca i64
  %v1309 = alloca i64
  %v1310 = alloca i64
  %v1311 = alloca i64
  %v1312 = alloca i64
  %v1313 = alloca i64
  %v1314 = alloca i64
  %v1315 = alloca i64
  %v1316 = alloca i64
  %v1317 = alloca i64
  %v1319 = alloca %List
  %v1333 = alloca i64
  %v1336 = alloca i1
  %v1347 = alloca i1
  %v1377 = alloca i1
  %v1394 = alloca i1
  %v1411 = alloca i1
  store i64 %a0, ptr %v1255
  store i64 %a1, ptr %v1256
  store i64 %a2, ptr %v1257
  store i64 %a3, ptr %v1258
  store i64 %a4, ptr %v1259
  store i64 %a5, ptr %v1260
  br label %start
start:
  %t1262 = load i64, ptr %v1256
  %t1263 = icmp slt i64 %t1262, 1
  store i1 %t1263, ptr %v1264
  br i1 %t1263, label %done1266, label %rhs1265
rhs1265:
  %t1267 = load i64, ptr %v1256
  %t1268 = icmp sgt i64 %t1267, 12
  store i1 %t1268, ptr %v1264
  br label %done1266
done1266:
  %t1269 = load i1, ptr %v1264
  br i1 %t1269, label %then1270, label %else1271
then1270:
  %t1272 = load i64, ptr %v1256
  %t1273 = call ptr @__niv_int_str(i64 %t1272)
  %t1274 = call ptr @__niv_cat(ptr @.s49, ptr %t1273)
  %t1275 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1276 = insertvalue { i8, double, ptr } %t1275, double 0.0, 1
  %t1277 = insertvalue { i8, double, ptr } %t1276, ptr %t1274, 2
  ret { i8, double, ptr } %t1277
else1271:
  br label %endif1261
endif1261:
  %t1278 = load i64, ptr %v1255
  %t1280 = icmp eq i64 4, 0
  br i1 %t1280, label %div01281, label %divok1282
div01281:
  call void @__niv_div0()
  unreachable
divok1282:
  %t1279 = srem i64 %t1278, 4
  %t1283 = icmp eq i64 %t1279, 0
  store i1 %t1283, ptr %v1284
  br i1 %t1283, label %rhs1285, label %done1286
rhs1285:
  %t1287 = load i64, ptr %v1255
  %t1289 = icmp eq i64 100, 0
  br i1 %t1289, label %div01290, label %divok1291
div01290:
  call void @__niv_div0()
  unreachable
divok1291:
  %t1288 = srem i64 %t1287, 100
  %t1292 = icmp ne i64 %t1288, 0
  store i1 %t1292, ptr %v1284
  br label %done1286
done1286:
  %t1293 = load i1, ptr %v1284
  store i1 %t1293, ptr %v1294
  br i1 %t1293, label %done1296, label %rhs1295
rhs1295:
  %t1297 = load i64, ptr %v1255
  %t1299 = icmp eq i64 400, 0
  br i1 %t1299, label %div01300, label %divok1301
div01300:
  call void @__niv_div0()
  unreachable
divok1301:
  %t1298 = srem i64 %t1297, 400
  %t1302 = icmp eq i64 %t1298, 0
  store i1 %t1302, ptr %v1294
  br label %done1296
done1296:
  %t1303 = load i1, ptr %v1294
  store i1 %t1303, ptr %v1304
  store %List zeroinitializer, ptr %v1305
  store i64 31, ptr %v1306
  call void @__niv_push(ptr %v1305, ptr %v1306, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 28, ptr %v1307
  call void @__niv_push(ptr %v1305, ptr %v1307, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1308
  call void @__niv_push(ptr %v1305, ptr %v1308, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 30, ptr %v1309
  call void @__niv_push(ptr %v1305, ptr %v1309, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1310
  call void @__niv_push(ptr %v1305, ptr %v1310, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 30, ptr %v1311
  call void @__niv_push(ptr %v1305, ptr %v1311, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1312
  call void @__niv_push(ptr %v1305, ptr %v1312, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1313
  call void @__niv_push(ptr %v1305, ptr %v1313, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 30, ptr %v1314
  call void @__niv_push(ptr %v1305, ptr %v1314, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1315
  call void @__niv_push(ptr %v1305, ptr %v1315, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 30, ptr %v1316
  call void @__niv_push(ptr %v1305, ptr %v1316, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 31, ptr %v1317
  call void @__niv_push(ptr %v1305, ptr %v1317, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t1318 = load %List, ptr %v1305
  store %List %t1318, ptr %v1319
  %t1320 = load i64, ptr %v1256
  %t1322 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1320, i64 1)
  %t1321 = extractvalue { i64, i1 } %t1322, 0
  %t1323 = extractvalue { i64, i1 } %t1322, 1
  br i1 %t1323, label %szbad1324, label %szok1325
szbad1324:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1325:
  %t1326 = getelementptr %List, ptr %v1319, i32 0, i32 0
  %t1327 = load i64, ptr %t1326
  %t1328 = call i64 @__niv_idx(i64 %t1327, i64 %t1321, ptr @.s50)
  %t1329 = getelementptr %List, ptr %v1319, i32 0, i32 2
  %t1330 = load ptr, ptr %t1329
  %t1331 = getelementptr i64, ptr %t1330, i64 %t1328
  %t1332 = load i64, ptr %t1331
  store i64 %t1332, ptr %v1333
  %t1335 = load i1, ptr %v1304
  store i1 %t1335, ptr %v1336
  br i1 %t1335, label %rhs1337, label %done1338
rhs1337:
  %t1339 = load i64, ptr %v1256
  %t1340 = icmp eq i64 %t1339, 2
  store i1 %t1340, ptr %v1336
  br label %done1338
done1338:
  %t1341 = load i1, ptr %v1336
  br i1 %t1341, label %then1342, label %else1343
then1342:
  store i64 29, ptr %v1333
  br label %endif1334
else1343:
  br label %endif1334
endif1334:
  %t1345 = load i64, ptr %v1257
  %t1346 = icmp slt i64 %t1345, 1
  store i1 %t1346, ptr %v1347
  br i1 %t1346, label %done1349, label %rhs1348
rhs1348:
  %t1350 = load i64, ptr %v1257
  %t1351 = load i64, ptr %v1333
  %t1352 = icmp sgt i64 %t1350, %t1351
  store i1 %t1352, ptr %v1347
  br label %done1349
done1349:
  %t1353 = load i1, ptr %v1347
  br i1 %t1353, label %then1354, label %else1355
then1354:
  %t1356 = load i64, ptr %v1256
  %t1357 = call ptr @__niv_int_str(i64 %t1356)
  %t1358 = call ptr @__niv_cat(ptr @.s51, ptr %t1357)
  %t1359 = call ptr @__niv_cat(ptr %t1358, ptr @.s52)
  %t1360 = load i64, ptr %v1255
  %t1361 = call ptr @__niv_int_str(i64 %t1360)
  %t1362 = call ptr @__niv_cat(ptr %t1359, ptr %t1361)
  %t1363 = call ptr @__niv_cat(ptr %t1362, ptr @.s53)
  %t1364 = load i64, ptr %v1333
  %t1365 = call ptr @__niv_int_str(i64 %t1364)
  %t1366 = call ptr @__niv_cat(ptr %t1363, ptr %t1365)
  %t1367 = call ptr @__niv_cat(ptr %t1366, ptr @.s54)
  %t1368 = load i64, ptr %v1257
  %t1369 = call ptr @__niv_int_str(i64 %t1368)
  %t1370 = call ptr @__niv_cat(ptr %t1367, ptr %t1369)
  %t1371 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1372 = insertvalue { i8, double, ptr } %t1371, double 0.0, 1
  %t1373 = insertvalue { i8, double, ptr } %t1372, ptr %t1370, 2
  ret { i8, double, ptr } %t1373
else1355:
  br label %endif1344
endif1344:
  %t1375 = load i64, ptr %v1258
  %t1376 = icmp slt i64 %t1375, 0
  store i1 %t1376, ptr %v1377
  br i1 %t1376, label %done1379, label %rhs1378
rhs1378:
  %t1380 = load i64, ptr %v1258
  %t1381 = icmp sgt i64 %t1380, 23
  store i1 %t1381, ptr %v1377
  br label %done1379
done1379:
  %t1382 = load i1, ptr %v1377
  br i1 %t1382, label %then1383, label %else1384
then1383:
  %t1385 = load i64, ptr %v1258
  %t1386 = call ptr @__niv_int_str(i64 %t1385)
  %t1387 = call ptr @__niv_cat(ptr @.s55, ptr %t1386)
  %t1388 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1389 = insertvalue { i8, double, ptr } %t1388, double 0.0, 1
  %t1390 = insertvalue { i8, double, ptr } %t1389, ptr %t1387, 2
  ret { i8, double, ptr } %t1390
else1384:
  br label %endif1374
endif1374:
  %t1392 = load i64, ptr %v1259
  %t1393 = icmp slt i64 %t1392, 0
  store i1 %t1393, ptr %v1394
  br i1 %t1393, label %done1396, label %rhs1395
rhs1395:
  %t1397 = load i64, ptr %v1259
  %t1398 = icmp sgt i64 %t1397, 59
  store i1 %t1398, ptr %v1394
  br label %done1396
done1396:
  %t1399 = load i1, ptr %v1394
  br i1 %t1399, label %then1400, label %else1401
then1400:
  %t1402 = load i64, ptr %v1259
  %t1403 = call ptr @__niv_int_str(i64 %t1402)
  %t1404 = call ptr @__niv_cat(ptr @.s56, ptr %t1403)
  %t1405 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1406 = insertvalue { i8, double, ptr } %t1405, double 0.0, 1
  %t1407 = insertvalue { i8, double, ptr } %t1406, ptr %t1404, 2
  ret { i8, double, ptr } %t1407
else1401:
  br label %endif1391
endif1391:
  %t1409 = load i64, ptr %v1260
  %t1410 = icmp slt i64 %t1409, 0
  store i1 %t1410, ptr %v1411
  br i1 %t1410, label %done1413, label %rhs1412
rhs1412:
  %t1414 = load i64, ptr %v1260
  %t1415 = icmp sgt i64 %t1414, 59
  store i1 %t1415, ptr %v1411
  br label %done1413
done1413:
  %t1416 = load i1, ptr %v1411
  br i1 %t1416, label %then1417, label %else1418
then1417:
  %t1419 = load i64, ptr %v1260
  %t1420 = call ptr @__niv_int_str(i64 %t1419)
  %t1421 = call ptr @__niv_cat(ptr @.s57, ptr %t1420)
  %t1422 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1423 = insertvalue { i8, double, ptr } %t1422, double 0.0, 1
  %t1424 = insertvalue { i8, double, ptr } %t1423, ptr %t1421, 2
  ret { i8, double, ptr } %t1424
else1418:
  br label %endif1408
endif1408:
  %t1425 = load i64, ptr %v1255
  %t1426 = load i64, ptr %v1256
  %t1427 = load i64, ptr %v1257
  %t1428 = call i64 @"nv.t_days"(i64 %t1425, i64 %t1426, i64 %t1427)
  %t1430 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t1428, i64 86400)
  %t1429 = extractvalue { i64, i1 } %t1430, 0
  %t1431 = extractvalue { i64, i1 } %t1430, 1
  br i1 %t1431, label %szbad1432, label %szok1433
szbad1432:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok1433:
  %t1434 = load i64, ptr %v1258
  %t1436 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t1434, i64 3600)
  %t1435 = extractvalue { i64, i1 } %t1436, 0
  %t1437 = extractvalue { i64, i1 } %t1436, 1
  br i1 %t1437, label %szbad1438, label %szok1439
szbad1438:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok1439:
  %t1441 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1429, i64 %t1435)
  %t1440 = extractvalue { i64, i1 } %t1441, 0
  %t1442 = extractvalue { i64, i1 } %t1441, 1
  br i1 %t1442, label %szbad1443, label %szok1444
szbad1443:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1444:
  %t1445 = load i64, ptr %v1259
  %t1447 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t1445, i64 60)
  %t1446 = extractvalue { i64, i1 } %t1447, 0
  %t1448 = extractvalue { i64, i1 } %t1447, 1
  br i1 %t1448, label %szbad1449, label %szok1450
szbad1449:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok1450:
  %t1452 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1440, i64 %t1446)
  %t1451 = extractvalue { i64, i1 } %t1452, 0
  %t1453 = extractvalue { i64, i1 } %t1452, 1
  br i1 %t1453, label %szbad1454, label %szok1455
szbad1454:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1455:
  %t1456 = load i64, ptr %v1260
  %t1458 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1451, i64 %t1456)
  %t1457 = extractvalue { i64, i1 } %t1458, 0
  %t1459 = extractvalue { i64, i1 } %t1458, 1
  br i1 %t1459, label %szbad1460, label %szok1461
szbad1460:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1461:
  %t1462 = sitofp i64 %t1457 to double
  %t1463 = insertvalue { i8, double, ptr } undef, i8 1, 0
  %t1464 = insertvalue { i8, double, ptr } %t1463, double %t1462, 1
  %t1465 = insertvalue { i8, double, ptr } %t1464, ptr null, 2
  ret { i8, double, ptr } %t1465
}
define double @"nv.time_make"(i64 %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4, i64 %a5) {
entry:
  %v1466 = alloca i64
  %v1467 = alloca i64
  %v1468 = alloca i64
  %v1469 = alloca i64
  %v1470 = alloca i64
  %v1471 = alloca i64
  %v1479 = alloca { i8, double, ptr }
  store i64 %a0, ptr %v1466
  store i64 %a1, ptr %v1467
  store i64 %a2, ptr %v1468
  store i64 %a3, ptr %v1469
  store i64 %a4, ptr %v1470
  store i64 %a5, ptr %v1471
  br label %start
start:
  %t1472 = load i64, ptr %v1466
  %t1473 = load i64, ptr %v1467
  %t1474 = load i64, ptr %v1468
  %t1475 = load i64, ptr %v1469
  %t1476 = load i64, ptr %v1470
  %t1477 = load i64, ptr %v1471
  %t1478 = call { i8, double, ptr } @"nv.time_try_make"(i64 %t1472, i64 %t1473, i64 %t1474, i64 %t1475, i64 %t1476, i64 %t1477)
  store { i8, double, ptr } %t1478, ptr %v1479
  %t1481 = load { i8, double, ptr }, ptr %v1479
  %t1482 = extractvalue { i8, double, ptr } %t1481, 0
  %t1483 = icmp ne i8 %t1482, 0
  %t1484 = xor i1 %t1483, true
  br i1 %t1484, label %then1485, label %else1486
then1485:
  %t1487 = load { i8, double, ptr }, ptr %v1479
  %t1488 = extractvalue { i8, double, ptr } %t1487, 0
  %t1489 = icmp ne i8 %t1488, 0
  %t1490 = extractvalue { i8, double, ptr } %t1487, 2
  %t1491 = call ptr @__niv_cat(ptr @.s58, ptr %t1490)
  %t1493 = call ptr @__niv_cat(ptr %t1491, ptr @.s2)
  call void @__niv_crash(ptr %t1493)
  unreachable
else1486:
  br label %endif1480
endif1480:
  %t1494 = load { i8, double, ptr }, ptr %v1479
  %t1495 = extractvalue { i8, double, ptr } %t1494, 0
  %t1496 = icmp ne i8 %t1495, 0
  br i1 %t1496, label %unwok1497, label %unwbad1498
unwbad1498:
  %t1499 = extractvalue { i8, double, ptr } %t1494, 2
  %t1500 = call ptr @__niv_cat(ptr @.s61, ptr %t1499)
  call void @__niv_crash(ptr %t1500)
  unreachable
unwok1497:
  %t1501 = extractvalue { i8, double, ptr } %t1494, 1
  ret double %t1501
}
define { i8, %List, ptr } @"nv.t_ints"(ptr %a0, ptr %a1) {
entry:
  %v1502 = alloca ptr
  %v1503 = alloca ptr
  %v1504 = alloca %List
  %v1507 = alloca %List
  %v1511 = alloca i64
  %v1520 = alloca ptr
  %v1523 = alloca ptr
  %v1525 = alloca { i8, i64, ptr }
  %v1527 = alloca { i8, i64, ptr }
  %v1546 = alloca i64
  store ptr %a0, ptr %v1502
  store ptr %a1, ptr %v1503
  br label %start
start:
  store %List zeroinitializer, ptr %v1504
  %t1505 = load ptr, ptr %v1502
  %t1506 = load ptr, ptr %v1503
  call void @nv_split(ptr %v1507, ptr %t1505, ptr %t1506)
  %t1508 = load %List, ptr %v1507
  %t1509 = extractvalue %List %t1508, 0
  %t1510 = extractvalue %List %t1508, 2
  store i64 0, ptr %v1511
  br label %fhead1512
fhead1512:
  %t1516 = load i64, ptr %v1511
  %t1517 = icmp slt i64 %t1516, %t1509
  br i1 %t1517, label %fbody1513, label %fdone1515
fbody1513:
  %t1518 = getelementptr ptr, ptr %t1510, i64 %t1516
  %t1519 = load ptr, ptr %t1518
  store ptr %t1519, ptr %v1520
  %t1521 = load ptr, ptr %v1520
  %t1522 = call ptr @nv_trim_x(ptr %t1521, i32 1, i32 1)
  store ptr %t1522, ptr %v1523
  %t1524 = load ptr, ptr %v1523
  call void @nv_parse_int(ptr %v1525, ptr %t1524)
  %t1526 = load { i8, i64, ptr }, ptr %v1525
  store { i8, i64, ptr } %t1526, ptr %v1527
  %t1529 = load { i8, i64, ptr }, ptr %v1527
  %t1530 = extractvalue { i8, i64, ptr } %t1529, 0
  %t1531 = icmp ne i8 %t1530, 0
  %t1532 = xor i1 %t1531, true
  br i1 %t1532, label %then1533, label %else1534
then1533:
  %t1535 = insertvalue { i8, %List, ptr } undef, i8 0, 0
  %t1536 = insertvalue { i8, %List, ptr } %t1535, %List zeroinitializer, 1
  %t1537 = insertvalue { i8, %List, ptr } %t1536, ptr @.s62, 2
  ret { i8, %List, ptr } %t1537
else1534:
  br label %endif1528
endif1528:
  %t1538 = load { i8, i64, ptr }, ptr %v1527
  %t1539 = extractvalue { i8, i64, ptr } %t1538, 0
  %t1540 = icmp ne i8 %t1539, 0
  br i1 %t1540, label %unwok1541, label %unwbad1542
unwbad1542:
  %t1543 = extractvalue { i8, i64, ptr } %t1538, 2
  %t1544 = call ptr @__niv_cat(ptr @.s61, ptr %t1543)
  call void @__niv_crash(ptr %t1544)
  unreachable
unwok1541:
  %t1545 = extractvalue { i8, i64, ptr } %t1538, 1
  store i64 %t1545, ptr %v1546
  call void @__niv_push(ptr %v1504, ptr %v1546, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %fstep1514
fstep1514:
  %t1547 = load i64, ptr %v1511
  %t1548 = add i64 %t1547, 1
  store i64 %t1548, ptr %v1511
  br label %fhead1512
fdone1515:
  %t1549 = load %List, ptr %v1504
  %t1550 = call %List @"clone.List_of_Int"(%List %t1549)
  %t1551 = insertvalue { i8, %List, ptr } undef, i8 1, 0
  %t1552 = insertvalue { i8, %List, ptr } %t1551, %List %t1550, 1
  %t1553 = insertvalue { i8, %List, ptr } %t1552, ptr null, 2
  ret { i8, %List, ptr } %t1553
}
define { i8, double, ptr } @"nv.time_parse"(ptr %a0) {
entry:
  %v1554 = alloca ptr
  %v1558 = alloca ptr
  %v1561 = alloca ptr
  %v1564 = alloca ptr
  %v1567 = alloca i64
  %v1569 = alloca ptr
  %v1570 = alloca ptr
  %v1571 = alloca i1
  %v1592 = alloca { i8, %List, ptr }
  %v1612 = alloca %List
  %v1623 = alloca %List
  %v1624 = alloca i64
  %v1625 = alloca i64
  %v1626 = alloca i64
  %v1628 = alloca %List
  %v1636 = alloca { i8, %List, ptr }
  %v1660 = alloca i1
  %v1679 = alloca i64
  store ptr %a0, ptr %v1554
  br label %start
start:
  %t1555 = load ptr, ptr %v1554
  %t1556 = call ptr @__niv_cat(ptr @.s63, ptr %t1555)
  %t1557 = call ptr @__niv_cat(ptr %t1556, ptr @.s64)
  store ptr %t1557, ptr %v1558
  %t1559 = load ptr, ptr %v1554
  %t1560 = call ptr @nv_trim_x(ptr %t1559, i32 1, i32 1)
  store ptr %t1560, ptr %v1561
  %t1562 = load ptr, ptr %v1561
  %t1563 = call ptr @nv_replace(ptr %t1562, ptr @.s65, ptr @.s66)
  store ptr %t1563, ptr %v1564
  %t1565 = load ptr, ptr %v1564
  %t1566 = call i64 @nv_find(ptr %t1565, ptr @.s66)
  store i64 %t1566, ptr %v1567
  %t1568 = load ptr, ptr %v1564
  store ptr %t1568, ptr %v1569
  store ptr @.s2, ptr %v1570
  store i1 false, ptr %v1571
  %t1573 = load i64, ptr %v1567
  %t1574 = icmp sge i64 %t1573, 0
  br i1 %t1574, label %then1575, label %else1576
then1575:
  %t1577 = load ptr, ptr %v1564
  %t1578 = load i64, ptr %v1567
  %t1579 = call ptr @nv_slice(ptr %t1577, i64 0, i64 %t1578)
  store ptr %t1579, ptr %v1569
  %t1580 = load ptr, ptr %v1564
  %t1581 = load i64, ptr %v1567
  %t1583 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1581, i64 1)
  %t1582 = extractvalue { i64, i1 } %t1583, 0
  %t1584 = extractvalue { i64, i1 } %t1583, 1
  br i1 %t1584, label %szbad1585, label %szok1586
szbad1585:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1586:
  %t1587 = load ptr, ptr %v1564
  %t1588 = call i64 @__niv_ulen(ptr %t1587)
  %t1589 = call ptr @nv_slice(ptr %t1580, i64 %t1582, i64 %t1588)
  store ptr %t1589, ptr %v1570
  store i1 true, ptr %v1571
  br label %endif1572
else1576:
  br label %endif1572
endif1572:
  %t1590 = load ptr, ptr %v1569
  %t1591 = call { i8, %List, ptr } @"nv.t_ints"(ptr %t1590, ptr @.s67)
  store { i8, %List, ptr } %t1591, ptr %v1592
  %t1594 = load { i8, %List, ptr }, ptr %v1592
  %t1595 = extractvalue { i8, %List, ptr } %t1594, 0
  %t1596 = icmp ne i8 %t1595, 0
  %t1597 = xor i1 %t1596, true
  br i1 %t1597, label %then1598, label %else1599
then1598:
  %t1600 = load ptr, ptr %v1558
  %t1601 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1602 = insertvalue { i8, double, ptr } %t1601, double 0.0, 1
  %t1603 = insertvalue { i8, double, ptr } %t1602, ptr %t1600, 2
  ret { i8, double, ptr } %t1603
else1599:
  br label %endif1593
endif1593:
  %t1604 = load { i8, %List, ptr }, ptr %v1592
  %t1605 = extractvalue { i8, %List, ptr } %t1604, 0
  %t1606 = icmp ne i8 %t1605, 0
  br i1 %t1606, label %unwok1607, label %unwbad1608
unwbad1608:
  %t1609 = extractvalue { i8, %List, ptr } %t1604, 2
  %t1610 = call ptr @__niv_cat(ptr @.s61, ptr %t1609)
  call void @__niv_crash(ptr %t1610)
  unreachable
unwok1607:
  %t1611 = extractvalue { i8, %List, ptr } %t1604, 1
  store %List %t1611, ptr %v1612
  %t1614 = load %List, ptr %v1612
  %t1615 = extractvalue %List %t1614, 0
  %t1616 = icmp ne i64 %t1615, 3
  br i1 %t1616, label %then1617, label %else1618
then1617:
  %t1619 = load ptr, ptr %v1558
  %t1620 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1621 = insertvalue { i8, double, ptr } %t1620, double 0.0, 1
  %t1622 = insertvalue { i8, double, ptr } %t1621, ptr %t1619, 2
  ret { i8, double, ptr } %t1622
else1618:
  br label %endif1613
endif1613:
  store %List zeroinitializer, ptr %v1623
  store i64 0, ptr %v1624
  call void @__niv_push(ptr %v1623, ptr %v1624, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 0, ptr %v1625
  call void @__niv_push(ptr %v1623, ptr %v1625, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 0, ptr %v1626
  call void @__niv_push(ptr %v1623, ptr %v1626, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t1627 = load %List, ptr %v1623
  store %List %t1627, ptr %v1628
  %t1630 = load i1, ptr %v1571
  br i1 %t1630, label %then1631, label %else1632
then1631:
  %t1633 = load ptr, ptr %v1570
  %t1634 = call ptr @nv_trim_x(ptr %t1633, i32 1, i32 1)
  %t1635 = call { i8, %List, ptr } @"nv.t_ints"(ptr %t1634, ptr @.s68)
  store { i8, %List, ptr } %t1635, ptr %v1636
  %t1638 = load { i8, %List, ptr }, ptr %v1636
  %t1639 = extractvalue { i8, %List, ptr } %t1638, 0
  %t1640 = icmp ne i8 %t1639, 0
  %t1641 = xor i1 %t1640, true
  br i1 %t1641, label %then1642, label %else1643
then1642:
  %t1644 = load ptr, ptr %v1558
  %t1645 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1646 = insertvalue { i8, double, ptr } %t1645, double 0.0, 1
  %t1647 = insertvalue { i8, double, ptr } %t1646, ptr %t1644, 2
  ret { i8, double, ptr } %t1647
else1643:
  br label %endif1637
endif1637:
  %t1648 = load { i8, %List, ptr }, ptr %v1636
  %t1649 = extractvalue { i8, %List, ptr } %t1648, 0
  %t1650 = icmp ne i8 %t1649, 0
  br i1 %t1650, label %unwok1651, label %unwbad1652
unwbad1652:
  %t1653 = extractvalue { i8, %List, ptr } %t1648, 2
  %t1654 = call ptr @__niv_cat(ptr @.s61, ptr %t1653)
  call void @__niv_crash(ptr %t1654)
  unreachable
unwok1651:
  %t1655 = extractvalue { i8, %List, ptr } %t1648, 1
  store %List %t1655, ptr %v1628
  %t1657 = load %List, ptr %v1628
  %t1658 = extractvalue %List %t1657, 0
  %t1659 = icmp slt i64 %t1658, 2
  store i1 %t1659, ptr %v1660
  br i1 %t1659, label %done1662, label %rhs1661
rhs1661:
  %t1663 = load %List, ptr %v1628
  %t1664 = extractvalue %List %t1663, 0
  %t1665 = icmp sgt i64 %t1664, 3
  store i1 %t1665, ptr %v1660
  br label %done1662
done1662:
  %t1666 = load i1, ptr %v1660
  br i1 %t1666, label %then1667, label %else1668
then1667:
  %t1669 = load ptr, ptr %v1558
  %t1670 = insertvalue { i8, double, ptr } undef, i8 0, 0
  %t1671 = insertvalue { i8, double, ptr } %t1670, double 0.0, 1
  %t1672 = insertvalue { i8, double, ptr } %t1671, ptr %t1669, 2
  ret { i8, double, ptr } %t1672
else1668:
  br label %endif1656
endif1656:
  %t1674 = load %List, ptr %v1628
  %t1675 = extractvalue %List %t1674, 0
  %t1676 = icmp eq i64 %t1675, 2
  br i1 %t1676, label %then1677, label %else1678
then1677:
  store i64 0, ptr %v1679
  call void @__niv_push(ptr %v1628, ptr %v1679, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif1673
else1678:
  br label %endif1673
endif1673:
  br label %endif1629
else1632:
  br label %endif1629
endif1629:
  %t1680 = getelementptr %List, ptr %v1612, i32 0, i32 0
  %t1681 = load i64, ptr %t1680
  %t1682 = call i64 @__niv_idx(i64 %t1681, i64 0, ptr @.s69)
  %t1683 = getelementptr %List, ptr %v1612, i32 0, i32 2
  %t1684 = load ptr, ptr %t1683
  %t1685 = getelementptr i64, ptr %t1684, i64 %t1682
  %t1686 = load i64, ptr %t1685
  %t1687 = getelementptr %List, ptr %v1612, i32 0, i32 0
  %t1688 = load i64, ptr %t1687
  %t1689 = call i64 @__niv_idx(i64 %t1688, i64 1, ptr @.s69)
  %t1690 = getelementptr %List, ptr %v1612, i32 0, i32 2
  %t1691 = load ptr, ptr %t1690
  %t1692 = getelementptr i64, ptr %t1691, i64 %t1689
  %t1693 = load i64, ptr %t1692
  %t1694 = getelementptr %List, ptr %v1612, i32 0, i32 0
  %t1695 = load i64, ptr %t1694
  %t1696 = call i64 @__niv_idx(i64 %t1695, i64 2, ptr @.s69)
  %t1697 = getelementptr %List, ptr %v1612, i32 0, i32 2
  %t1698 = load ptr, ptr %t1697
  %t1699 = getelementptr i64, ptr %t1698, i64 %t1696
  %t1700 = load i64, ptr %t1699
  %t1701 = getelementptr %List, ptr %v1628, i32 0, i32 0
  %t1702 = load i64, ptr %t1701
  %t1703 = call i64 @__niv_idx(i64 %t1702, i64 0, ptr @.s70)
  %t1704 = getelementptr %List, ptr %v1628, i32 0, i32 2
  %t1705 = load ptr, ptr %t1704
  %t1706 = getelementptr i64, ptr %t1705, i64 %t1703
  %t1707 = load i64, ptr %t1706
  %t1708 = getelementptr %List, ptr %v1628, i32 0, i32 0
  %t1709 = load i64, ptr %t1708
  %t1710 = call i64 @__niv_idx(i64 %t1709, i64 1, ptr @.s70)
  %t1711 = getelementptr %List, ptr %v1628, i32 0, i32 2
  %t1712 = load ptr, ptr %t1711
  %t1713 = getelementptr i64, ptr %t1712, i64 %t1710
  %t1714 = load i64, ptr %t1713
  %t1715 = getelementptr %List, ptr %v1628, i32 0, i32 0
  %t1716 = load i64, ptr %t1715
  %t1717 = call i64 @__niv_idx(i64 %t1716, i64 2, ptr @.s70)
  %t1718 = getelementptr %List, ptr %v1628, i32 0, i32 2
  %t1719 = load ptr, ptr %t1718
  %t1720 = getelementptr i64, ptr %t1719, i64 %t1717
  %t1721 = load i64, ptr %t1720
  %t1722 = call { i8, double, ptr } @"nv.time_try_make"(i64 %t1686, i64 %t1693, i64 %t1700, i64 %t1707, i64 %t1714, i64 %t1721)
  ret { i8, double, ptr } %t1722
}
define { i8, double } @"nv.time_zone"(ptr %a0) {
entry:
  %v1723 = alloca ptr
  %v1726 = alloca ptr
  %v1729 = alloca ptr
  %v1731 = alloca %List
  %v1732 = alloca ptr
  %v1733 = alloca ptr
  %v1743 = alloca %List
  %v1744 = alloca ptr
  %v1745 = alloca ptr
  %v1746 = alloca ptr
  %v1747 = alloca ptr
  %v1748 = alloca ptr
  %v1749 = alloca ptr
  %v1759 = alloca %List
  %v1760 = alloca ptr
  %v1761 = alloca ptr
  %v1771 = alloca %List
  %v1772 = alloca ptr
  %v1773 = alloca ptr
  %v1783 = alloca %List
  %v1784 = alloca ptr
  %v1785 = alloca ptr
  %v1795 = alloca %List
  %v1796 = alloca ptr
  %v1797 = alloca ptr
  %v1807 = alloca %List
  %v1808 = alloca ptr
  %v1809 = alloca ptr
  %v1810 = alloca ptr
  %v1811 = alloca ptr
  %v1821 = alloca %List
  %v1822 = alloca ptr
  %v1823 = alloca ptr
  %v1824 = alloca ptr
  %v1825 = alloca ptr
  %v1835 = alloca %List
  %v1836 = alloca ptr
  %v1837 = alloca ptr
  %v1847 = alloca %List
  %v1848 = alloca ptr
  %v1849 = alloca ptr
  %v1850 = alloca ptr
  %v1851 = alloca ptr
  %v1852 = alloca ptr
  store ptr %a0, ptr %v1723
  br label %start
start:
  %t1724 = load ptr, ptr %v1723
  %t1725 = call ptr @nv_trim_x(ptr %t1724, i32 1, i32 1)
  store ptr %t1725, ptr %v1726
  %t1727 = load ptr, ptr %v1726
  %t1728 = call ptr @nv_lower(ptr %t1727)
  store ptr %t1728, ptr %v1729
  store %List zeroinitializer, ptr %v1731
  store ptr @.s71, ptr %v1732
  call void @__niv_push(ptr %v1731, ptr %v1732, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s72, ptr %v1733
  call void @__niv_push(ptr %v1731, ptr %v1733, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1734 = load %List, ptr %v1731
  %t1735 = load ptr, ptr %v1729
  %t1736 = call i1 @"has.String"(%List %t1734, ptr %t1735)
  br i1 %t1736, label %then1737, label %else1738
then1737:
  %t1739 = call double @strtod(ptr @.s73, ptr null)
  %t1740 = insertvalue { i8, double } undef, i8 1, 0
  %t1741 = insertvalue { i8, double } %t1740, double %t1739, 1
  ret { i8, double } %t1741
else1738:
  br label %endif1730
endif1730:
  store %List zeroinitializer, ptr %v1743
  store ptr @.s74, ptr %v1744
  call void @__niv_push(ptr %v1743, ptr %v1744, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s75, ptr %v1745
  call void @__niv_push(ptr %v1743, ptr %v1745, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s76, ptr %v1746
  call void @__niv_push(ptr %v1743, ptr %v1746, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s77, ptr %v1747
  call void @__niv_push(ptr %v1743, ptr %v1747, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s78, ptr %v1748
  call void @__niv_push(ptr %v1743, ptr %v1748, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s79, ptr %v1749
  call void @__niv_push(ptr %v1743, ptr %v1749, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1750 = load %List, ptr %v1743
  %t1751 = load ptr, ptr %v1729
  %t1752 = call i1 @"has.String"(%List %t1750, ptr %t1751)
  br i1 %t1752, label %then1753, label %else1754
then1753:
  %t1755 = call double @strtod(ptr @.s80, ptr null)
  %t1756 = insertvalue { i8, double } undef, i8 1, 0
  %t1757 = insertvalue { i8, double } %t1756, double %t1755, 1
  ret { i8, double } %t1757
else1754:
  br label %endif1742
endif1742:
  store %List zeroinitializer, ptr %v1759
  store ptr @.s81, ptr %v1760
  call void @__niv_push(ptr %v1759, ptr %v1760, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s82, ptr %v1761
  call void @__niv_push(ptr %v1759, ptr %v1761, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1762 = load %List, ptr %v1759
  %t1763 = load ptr, ptr %v1729
  %t1764 = call i1 @"has.String"(%List %t1762, ptr %t1763)
  br i1 %t1764, label %then1765, label %else1766
then1765:
  %t1767 = call double @strtod(ptr @.s83, ptr null)
  %t1768 = insertvalue { i8, double } undef, i8 1, 0
  %t1769 = insertvalue { i8, double } %t1768, double %t1767, 1
  ret { i8, double } %t1769
else1766:
  br label %endif1758
endif1758:
  store %List zeroinitializer, ptr %v1771
  store ptr @.s84, ptr %v1772
  call void @__niv_push(ptr %v1771, ptr %v1772, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s85, ptr %v1773
  call void @__niv_push(ptr %v1771, ptr %v1773, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1774 = load %List, ptr %v1771
  %t1775 = load ptr, ptr %v1729
  %t1776 = call i1 @"has.String"(%List %t1774, ptr %t1775)
  br i1 %t1776, label %then1777, label %else1778
then1777:
  %t1779 = call double @strtod(ptr @.s86, ptr null)
  %t1780 = insertvalue { i8, double } undef, i8 1, 0
  %t1781 = insertvalue { i8, double } %t1780, double %t1779, 1
  ret { i8, double } %t1781
else1778:
  br label %endif1770
endif1770:
  store %List zeroinitializer, ptr %v1783
  store ptr @.s87, ptr %v1784
  call void @__niv_push(ptr %v1783, ptr %v1784, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s88, ptr %v1785
  call void @__niv_push(ptr %v1783, ptr %v1785, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1786 = load %List, ptr %v1783
  %t1787 = load ptr, ptr %v1729
  %t1788 = call i1 @"has.String"(%List %t1786, ptr %t1787)
  br i1 %t1788, label %then1789, label %else1790
then1789:
  %t1791 = call double @strtod(ptr @.s89, ptr null)
  %t1792 = insertvalue { i8, double } undef, i8 1, 0
  %t1793 = insertvalue { i8, double } %t1792, double %t1791, 1
  ret { i8, double } %t1793
else1790:
  br label %endif1782
endif1782:
  store %List zeroinitializer, ptr %v1795
  store ptr @.s90, ptr %v1796
  call void @__niv_push(ptr %v1795, ptr %v1796, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s91, ptr %v1797
  call void @__niv_push(ptr %v1795, ptr %v1797, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1798 = load %List, ptr %v1795
  %t1799 = load ptr, ptr %v1729
  %t1800 = call i1 @"has.String"(%List %t1798, ptr %t1799)
  br i1 %t1800, label %then1801, label %else1802
then1801:
  %t1803 = call double @strtod(ptr @.s92, ptr null)
  %t1804 = insertvalue { i8, double } undef, i8 1, 0
  %t1805 = insertvalue { i8, double } %t1804, double %t1803, 1
  ret { i8, double } %t1805
else1802:
  br label %endif1794
endif1794:
  store %List zeroinitializer, ptr %v1807
  store ptr @.s93, ptr %v1808
  call void @__niv_push(ptr %v1807, ptr %v1808, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s94, ptr %v1809
  call void @__niv_push(ptr %v1807, ptr %v1809, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s95, ptr %v1810
  call void @__niv_push(ptr %v1807, ptr %v1810, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s96, ptr %v1811
  call void @__niv_push(ptr %v1807, ptr %v1811, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1812 = load %List, ptr %v1807
  %t1813 = load ptr, ptr %v1729
  %t1814 = call i1 @"has.String"(%List %t1812, ptr %t1813)
  br i1 %t1814, label %then1815, label %else1816
then1815:
  %t1817 = call double @strtod(ptr @.s97, ptr null)
  %t1818 = insertvalue { i8, double } undef, i8 1, 0
  %t1819 = insertvalue { i8, double } %t1818, double %t1817, 1
  ret { i8, double } %t1819
else1816:
  br label %endif1806
endif1806:
  store %List zeroinitializer, ptr %v1821
  store ptr @.s98, ptr %v1822
  call void @__niv_push(ptr %v1821, ptr %v1822, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s99, ptr %v1823
  call void @__niv_push(ptr %v1821, ptr %v1823, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s100, ptr %v1824
  call void @__niv_push(ptr %v1821, ptr %v1824, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s101, ptr %v1825
  call void @__niv_push(ptr %v1821, ptr %v1825, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1826 = load %List, ptr %v1821
  %t1827 = load ptr, ptr %v1729
  %t1828 = call i1 @"has.String"(%List %t1826, ptr %t1827)
  br i1 %t1828, label %then1829, label %else1830
then1829:
  %t1831 = call double @strtod(ptr @.s102, ptr null)
  %t1832 = insertvalue { i8, double } undef, i8 1, 0
  %t1833 = insertvalue { i8, double } %t1832, double %t1831, 1
  ret { i8, double } %t1833
else1830:
  br label %endif1820
endif1820:
  store %List zeroinitializer, ptr %v1835
  store ptr @.s103, ptr %v1836
  call void @__niv_push(ptr %v1835, ptr %v1836, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s104, ptr %v1837
  call void @__niv_push(ptr %v1835, ptr %v1837, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1838 = load %List, ptr %v1835
  %t1839 = load ptr, ptr %v1729
  %t1840 = call i1 @"has.String"(%List %t1838, ptr %t1839)
  br i1 %t1840, label %then1841, label %else1842
then1841:
  %t1843 = call double @strtod(ptr @.s105, ptr null)
  %t1844 = insertvalue { i8, double } undef, i8 1, 0
  %t1845 = insertvalue { i8, double } %t1844, double %t1843, 1
  ret { i8, double } %t1845
else1842:
  br label %endif1834
endif1834:
  store %List zeroinitializer, ptr %v1847
  store ptr @.s106, ptr %v1848
  call void @__niv_push(ptr %v1847, ptr %v1848, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s107, ptr %v1849
  call void @__niv_push(ptr %v1847, ptr %v1849, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s108, ptr %v1850
  call void @__niv_push(ptr %v1847, ptr %v1850, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s109, ptr %v1851
  call void @__niv_push(ptr %v1847, ptr %v1851, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s110, ptr %v1852
  call void @__niv_push(ptr %v1847, ptr %v1852, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1853 = load %List, ptr %v1847
  %t1854 = load ptr, ptr %v1729
  %t1855 = call i1 @"has.String"(%List %t1853, ptr %t1854)
  br i1 %t1855, label %then1856, label %else1857
then1856:
  %t1858 = call double @strtod(ptr @.s111, ptr null)
  %t1859 = insertvalue { i8, double } undef, i8 1, 0
  %t1860 = insertvalue { i8, double } %t1859, double %t1858, 1
  ret { i8, double } %t1860
else1857:
  br label %endif1846
endif1846:
  %t1861 = insertvalue { i8, double } undef, i8 0, 0
  %t1862 = insertvalue { i8, double } %t1861, double 0.0, 1
  ret { i8, double } %t1862
}
define i64 @"nv.t_sun_nth"(i64 %a0, i64 %a1, i64 %a2) {
entry:
  %v1863 = alloca i64
  %v1864 = alloca i64
  %v1865 = alloca i64
  %v1869 = alloca i64
  %v1877 = alloca i64
  store i64 %a0, ptr %v1863
  store i64 %a1, ptr %v1864
  store i64 %a2, ptr %v1865
  br label %start
start:
  %t1866 = load i64, ptr %v1863
  %t1867 = load i64, ptr %v1864
  %t1868 = call i64 @"nv.t_days"(i64 %t1866, i64 %t1867, i64 1)
  store i64 %t1868, ptr %v1869
  %t1870 = load i64, ptr %v1869
  %t1872 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1870, i64 4)
  %t1871 = extractvalue { i64, i1 } %t1872, 0
  %t1873 = extractvalue { i64, i1 } %t1872, 1
  br i1 %t1873, label %szbad1874, label %szok1875
szbad1874:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1875:
  %t1876 = call i64 @"nv.t_mod"(i64 %t1871, i64 7)
  store i64 %t1876, ptr %v1877
  %t1878 = load i64, ptr %v1869
  %t1879 = load i64, ptr %v1877
  %t1881 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 7, i64 %t1879)
  %t1880 = extractvalue { i64, i1 } %t1881, 0
  %t1882 = extractvalue { i64, i1 } %t1881, 1
  br i1 %t1882, label %szbad1883, label %szok1884
szbad1883:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1884:
  %t1886 = icmp eq i64 7, 0
  br i1 %t1886, label %div01887, label %divok1888
div01887:
  call void @__niv_div0()
  unreachable
divok1888:
  %t1885 = srem i64 %t1880, 7
  %t1890 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1878, i64 %t1885)
  %t1889 = extractvalue { i64, i1 } %t1890, 0
  %t1891 = extractvalue { i64, i1 } %t1890, 1
  br i1 %t1891, label %szbad1892, label %szok1893
szbad1892:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1893:
  %t1894 = load i64, ptr %v1865
  %t1896 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1894, i64 1)
  %t1895 = extractvalue { i64, i1 } %t1896, 0
  %t1897 = extractvalue { i64, i1 } %t1896, 1
  br i1 %t1897, label %szbad1898, label %szok1899
szbad1898:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1899:
  %t1901 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 7, i64 %t1895)
  %t1900 = extractvalue { i64, i1 } %t1901, 0
  %t1902 = extractvalue { i64, i1 } %t1901, 1
  br i1 %t1902, label %szbad1903, label %szok1904
szbad1903:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok1904:
  %t1906 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1889, i64 %t1900)
  %t1905 = extractvalue { i64, i1 } %t1906, 0
  %t1907 = extractvalue { i64, i1 } %t1906, 1
  br i1 %t1907, label %szbad1908, label %szok1909
szbad1908:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1909:
  ret i64 %t1905
}
define i64 @"nv.t_sun_last"(i64 %a0, i64 %a1) {
entry:
  %v1910 = alloca i64
  %v1911 = alloca i64
  %v1925 = alloca i64
  store i64 %a0, ptr %v1910
  store i64 %a1, ptr %v1911
  br label %start
start:
  %t1912 = load i64, ptr %v1910
  %t1913 = load i64, ptr %v1911
  %t1915 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1913, i64 1)
  %t1914 = extractvalue { i64, i1 } %t1915, 0
  %t1916 = extractvalue { i64, i1 } %t1915, 1
  br i1 %t1916, label %szbad1917, label %szok1918
szbad1917:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1918:
  %t1919 = call i64 @"nv.t_days"(i64 %t1912, i64 %t1914, i64 1)
  %t1921 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1919, i64 1)
  %t1920 = extractvalue { i64, i1 } %t1921, 0
  %t1922 = extractvalue { i64, i1 } %t1921, 1
  br i1 %t1922, label %szbad1923, label %szok1924
szbad1923:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1924:
  store i64 %t1920, ptr %v1925
  %t1927 = load i64, ptr %v1911
  %t1928 = icmp eq i64 %t1927, 12
  br i1 %t1928, label %then1929, label %else1930
then1929:
  %t1931 = load i64, ptr %v1910
  %t1933 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1931, i64 1)
  %t1932 = extractvalue { i64, i1 } %t1933, 0
  %t1934 = extractvalue { i64, i1 } %t1933, 1
  br i1 %t1934, label %szbad1935, label %szok1936
szbad1935:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1936:
  %t1937 = call i64 @"nv.t_days"(i64 %t1932, i64 1, i64 1)
  %t1939 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1937, i64 1)
  %t1938 = extractvalue { i64, i1 } %t1939, 0
  %t1940 = extractvalue { i64, i1 } %t1939, 1
  br i1 %t1940, label %szbad1941, label %szok1942
szbad1941:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1942:
  store i64 %t1938, ptr %v1925
  br label %endif1926
else1930:
  br label %endif1926
endif1926:
  %t1943 = load i64, ptr %v1925
  %t1944 = load i64, ptr %v1925
  %t1946 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t1944, i64 4)
  %t1945 = extractvalue { i64, i1 } %t1946, 0
  %t1947 = extractvalue { i64, i1 } %t1946, 1
  br i1 %t1947, label %szbad1948, label %szok1949
szbad1948:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok1949:
  %t1950 = call i64 @"nv.t_mod"(i64 %t1945, i64 7)
  %t1952 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t1943, i64 %t1950)
  %t1951 = extractvalue { i64, i1 } %t1952, 0
  %t1953 = extractvalue { i64, i1 } %t1952, 1
  br i1 %t1953, label %szbad1954, label %szok1955
szbad1954:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok1955:
  ret i64 %t1951
}
define { i8, double } @"nv.time_zone_at"(ptr %a0, double %a1) {
entry:
  %v1956 = alloca ptr
  %v1957 = alloca double
  %v1960 = alloca ptr
  %v1963 = alloca ptr
  %v1965 = alloca double
  %v1966 = alloca i64
  %v1968 = alloca %List
  %v1969 = alloca ptr
  %v1970 = alloca ptr
  %v1971 = alloca ptr
  %v1972 = alloca ptr
  %v1973 = alloca ptr
  %v1974 = alloca ptr
  %v1983 = alloca %List
  %v1984 = alloca ptr
  %v1985 = alloca ptr
  %v1986 = alloca ptr
  %v1987 = alloca ptr
  %v1996 = alloca %List
  %v1997 = alloca ptr
  %v1998 = alloca ptr
  %v2007 = alloca %List
  %v2008 = alloca ptr
  %v2009 = alloca ptr
  %v2010 = alloca ptr
  %v2011 = alloca ptr
  %v2012 = alloca ptr
  %v2013 = alloca ptr
  %v2022 = alloca %List
  %v2023 = alloca ptr
  %v2024 = alloca ptr
  %v2025 = alloca ptr
  %v2026 = alloca ptr
  %v2033 = alloca %List
  %v2034 = alloca ptr
  %v2035 = alloca ptr
  %v2036 = alloca ptr
  %v2037 = alloca ptr
  %v2038 = alloca ptr
  %v2039 = alloca ptr
  %v2040 = alloca ptr
  %v2041 = alloca ptr
  %v2042 = alloca ptr
  %v2043 = alloca ptr
  %v2044 = alloca ptr
  %v2052 = alloca %List
  %v2053 = alloca ptr
  %v2054 = alloca ptr
  %v2055 = alloca ptr
  %v2056 = alloca ptr
  %v2064 = alloca %List
  %v2065 = alloca ptr
  %v2066 = alloca ptr
  %v2067 = alloca ptr
  %v2075 = alloca %List
  %v2076 = alloca ptr
  %v2077 = alloca ptr
  %v2094 = alloca i64
  %v2096 = alloca double
  %v2097 = alloca i1
  %v2116 = alloca double
  %v2132 = alloca double
  %v2136 = alloca i1
  %v2165 = alloca i1
  %v2206 = alloca i1
  %v2247 = alloca i1
  store ptr %a0, ptr %v1956
  store double %a1, ptr %v1957
  br label %start
start:
  %t1958 = load ptr, ptr %v1956
  %t1959 = call ptr @nv_trim_x(ptr %t1958, i32 1, i32 1)
  store ptr %t1959, ptr %v1960
  %t1961 = load ptr, ptr %v1960
  %t1962 = call ptr @nv_lower(ptr %t1961)
  store ptr %t1962, ptr %v1963
  %t1964 = call double @strtod(ptr @.s73, ptr null)
  store double %t1964, ptr %v1965
  store i64 0, ptr %v1966
  store %List zeroinitializer, ptr %v1968
  store ptr @.s112, ptr %v1969
  call void @__niv_push(ptr %v1968, ptr %v1969, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s113, ptr %v1970
  call void @__niv_push(ptr %v1968, ptr %v1970, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s114, ptr %v1971
  call void @__niv_push(ptr %v1968, ptr %v1971, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s115, ptr %v1972
  call void @__niv_push(ptr %v1968, ptr %v1972, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s116, ptr %v1973
  call void @__niv_push(ptr %v1968, ptr %v1973, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s117, ptr %v1974
  call void @__niv_push(ptr %v1968, ptr %v1974, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1975 = load %List, ptr %v1968
  %t1976 = load ptr, ptr %v1963
  %t1977 = call i1 @"has.String"(%List %t1975, ptr %t1976)
  br i1 %t1977, label %then1978, label %else1979
then1978:
  %t1980 = call double @strtod(ptr @.s83, ptr null)
  %t1981 = fneg double %t1980
  store double %t1981, ptr %v1965
  store i64 1, ptr %v1966
  br label %endif1967
else1979:
  br label %endif1967
endif1967:
  store %List zeroinitializer, ptr %v1983
  store ptr @.s118, ptr %v1984
  call void @__niv_push(ptr %v1983, ptr %v1984, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s119, ptr %v1985
  call void @__niv_push(ptr %v1983, ptr %v1985, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s120, ptr %v1986
  call void @__niv_push(ptr %v1983, ptr %v1986, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s121, ptr %v1987
  call void @__niv_push(ptr %v1983, ptr %v1987, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1988 = load %List, ptr %v1983
  %t1989 = load ptr, ptr %v1963
  %t1990 = call i1 @"has.String"(%List %t1988, ptr %t1989)
  br i1 %t1990, label %then1991, label %else1992
then1991:
  %t1993 = call double @strtod(ptr @.s89, ptr null)
  %t1994 = fneg double %t1993
  store double %t1994, ptr %v1965
  store i64 1, ptr %v1966
  br label %endif1982
else1992:
  br label %endif1982
endif1982:
  store %List zeroinitializer, ptr %v1996
  store ptr @.s122, ptr %v1997
  call void @__niv_push(ptr %v1996, ptr %v1997, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s123, ptr %v1998
  call void @__niv_push(ptr %v1996, ptr %v1998, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t1999 = load %List, ptr %v1996
  %t2000 = load ptr, ptr %v1963
  %t2001 = call i1 @"has.String"(%List %t1999, ptr %t2000)
  br i1 %t2001, label %then2002, label %else2003
then2002:
  %t2004 = call double @strtod(ptr @.s92, ptr null)
  %t2005 = fneg double %t2004
  store double %t2005, ptr %v1965
  store i64 1, ptr %v1966
  br label %endif1995
else2003:
  br label %endif1995
endif1995:
  store %List zeroinitializer, ptr %v2007
  store ptr @.s124, ptr %v2008
  call void @__niv_push(ptr %v2007, ptr %v2008, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s125, ptr %v2009
  call void @__niv_push(ptr %v2007, ptr %v2009, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s126, ptr %v2010
  call void @__niv_push(ptr %v2007, ptr %v2010, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s127, ptr %v2011
  call void @__niv_push(ptr %v2007, ptr %v2011, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s128, ptr %v2012
  call void @__niv_push(ptr %v2007, ptr %v2012, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s129, ptr %v2013
  call void @__niv_push(ptr %v2007, ptr %v2013, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2014 = load %List, ptr %v2007
  %t2015 = load ptr, ptr %v1963
  %t2016 = call i1 @"has.String"(%List %t2014, ptr %t2015)
  br i1 %t2016, label %then2017, label %else2018
then2017:
  %t2019 = call double @strtod(ptr @.s97, ptr null)
  %t2020 = fneg double %t2019
  store double %t2020, ptr %v1965
  store i64 1, ptr %v1966
  br label %endif2006
else2018:
  br label %endif2006
endif2006:
  store %List zeroinitializer, ptr %v2022
  store ptr @.s130, ptr %v2023
  call void @__niv_push(ptr %v2022, ptr %v2023, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s131, ptr %v2024
  call void @__niv_push(ptr %v2022, ptr %v2024, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s132, ptr %v2025
  call void @__niv_push(ptr %v2022, ptr %v2025, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s133, ptr %v2026
  call void @__niv_push(ptr %v2022, ptr %v2026, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2027 = load %List, ptr %v2022
  %t2028 = load ptr, ptr %v1963
  %t2029 = call i1 @"has.String"(%List %t2027, ptr %t2028)
  br i1 %t2029, label %then2030, label %else2031
then2030:
  store i64 2, ptr %v1966
  br label %endif2021
else2031:
  br label %endif2021
endif2021:
  store %List zeroinitializer, ptr %v2033
  store ptr @.s134, ptr %v2034
  call void @__niv_push(ptr %v2033, ptr %v2034, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s135, ptr %v2035
  call void @__niv_push(ptr %v2033, ptr %v2035, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s136, ptr %v2036
  call void @__niv_push(ptr %v2033, ptr %v2036, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s137, ptr %v2037
  call void @__niv_push(ptr %v2033, ptr %v2037, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s138, ptr %v2038
  call void @__niv_push(ptr %v2033, ptr %v2038, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s139, ptr %v2039
  call void @__niv_push(ptr %v2033, ptr %v2039, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s140, ptr %v2040
  call void @__niv_push(ptr %v2033, ptr %v2040, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s141, ptr %v2041
  call void @__niv_push(ptr %v2033, ptr %v2041, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s142, ptr %v2042
  call void @__niv_push(ptr %v2033, ptr %v2042, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s143, ptr %v2043
  call void @__niv_push(ptr %v2033, ptr %v2043, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s144, ptr %v2044
  call void @__niv_push(ptr %v2033, ptr %v2044, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2045 = load %List, ptr %v2033
  %t2046 = load ptr, ptr %v1963
  %t2047 = call i1 @"has.String"(%List %t2045, ptr %t2046)
  br i1 %t2047, label %then2048, label %else2049
then2048:
  %t2050 = call double @strtod(ptr @.s145, ptr null)
  store double %t2050, ptr %v1965
  store i64 2, ptr %v1966
  br label %endif2032
else2049:
  br label %endif2032
endif2032:
  store %List zeroinitializer, ptr %v2052
  store ptr @.s146, ptr %v2053
  call void @__niv_push(ptr %v2052, ptr %v2053, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s147, ptr %v2054
  call void @__niv_push(ptr %v2052, ptr %v2054, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s148, ptr %v2055
  call void @__niv_push(ptr %v2052, ptr %v2055, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s149, ptr %v2056
  call void @__niv_push(ptr %v2052, ptr %v2056, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2057 = load %List, ptr %v2052
  %t2058 = load ptr, ptr %v1963
  %t2059 = call i1 @"has.String"(%List %t2057, ptr %t2058)
  br i1 %t2059, label %then2060, label %else2061
then2060:
  %t2062 = call double @strtod(ptr @.s150, ptr null)
  store double %t2062, ptr %v1965
  store i64 2, ptr %v1966
  br label %endif2051
else2061:
  br label %endif2051
endif2051:
  store %List zeroinitializer, ptr %v2064
  store ptr @.s151, ptr %v2065
  call void @__niv_push(ptr %v2064, ptr %v2065, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s152, ptr %v2066
  call void @__niv_push(ptr %v2064, ptr %v2066, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s153, ptr %v2067
  call void @__niv_push(ptr %v2064, ptr %v2067, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2068 = load %List, ptr %v2064
  %t2069 = load ptr, ptr %v1963
  %t2070 = call i1 @"has.String"(%List %t2068, ptr %t2069)
  br i1 %t2070, label %then2071, label %else2072
then2071:
  %t2073 = call double @strtod(ptr @.s154, ptr null)
  store double %t2073, ptr %v1965
  store i64 3, ptr %v1966
  br label %endif2063
else2072:
  br label %endif2063
endif2063:
  store %List zeroinitializer, ptr %v2075
  store ptr @.s155, ptr %v2076
  call void @__niv_push(ptr %v2075, ptr %v2076, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s156, ptr %v2077
  call void @__niv_push(ptr %v2075, ptr %v2077, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2078 = load %List, ptr %v2075
  %t2079 = load ptr, ptr %v1963
  %t2080 = call i1 @"has.String"(%List %t2078, ptr %t2079)
  br i1 %t2080, label %then2081, label %else2082
then2081:
  %t2083 = call double @strtod(ptr @.s157, ptr null)
  store double %t2083, ptr %v1965
  store i64 4, ptr %v1966
  br label %endif2074
else2082:
  br label %endif2074
endif2074:
  %t2085 = load i64, ptr %v1966
  %t2086 = icmp eq i64 %t2085, 0
  br i1 %t2086, label %then2087, label %else2088
then2087:
  %t2089 = load ptr, ptr %v1963
  %t2090 = call { i8, double } @"nv.time_zone"(ptr %t2089)
  ret { i8, double } %t2090
else2088:
  br label %endif2084
endif2084:
  %t2091 = load double, ptr %v1957
  %t2092 = call double @strtod(ptr @.s73, ptr null)
  %t2093 = call i64 @"nv.time_part"(double %t2091, double %t2092, i64 0)
  store i64 %t2093, ptr %v2094
  %t2095 = call double @strtod(ptr @.s158, ptr null)
  store double %t2095, ptr %v2096
  store i1 false, ptr %v2097
  %t2099 = load i64, ptr %v1966
  %t2100 = icmp eq i64 %t2099, 1
  br i1 %t2100, label %then2101, label %else2102
then2101:
  %t2103 = load i64, ptr %v2094
  %t2104 = call i64 @"nv.t_sun_nth"(i64 %t2103, i64 3, i64 2)
  %t2105 = sitofp i64 %t2104 to double
  %t2106 = load double, ptr %v2096
  %t2107 = fmul double %t2105, %t2106
  %t2108 = call double @strtod(ptr @.s150, ptr null)
  %t2109 = call double @strtod(ptr @.s8, ptr null)
  %t2110 = fmul double %t2108, %t2109
  %t2111 = fadd double %t2107, %t2110
  %t2112 = load double, ptr %v1965
  %t2113 = call double @strtod(ptr @.s8, ptr null)
  %t2114 = fmul double %t2112, %t2113
  %t2115 = fsub double %t2111, %t2114
  store double %t2115, ptr %v2116
  %t2117 = load i64, ptr %v2094
  %t2118 = call i64 @"nv.t_sun_nth"(i64 %t2117, i64 11, i64 1)
  %t2119 = sitofp i64 %t2118 to double
  %t2120 = load double, ptr %v2096
  %t2121 = fmul double %t2119, %t2120
  %t2122 = call double @strtod(ptr @.s150, ptr null)
  %t2123 = call double @strtod(ptr @.s8, ptr null)
  %t2124 = fmul double %t2122, %t2123
  %t2125 = fadd double %t2121, %t2124
  %t2126 = load double, ptr %v1965
  %t2127 = call double @strtod(ptr @.s145, ptr null)
  %t2128 = fadd double %t2126, %t2127
  %t2129 = call double @strtod(ptr @.s8, ptr null)
  %t2130 = fmul double %t2128, %t2129
  %t2131 = fsub double %t2125, %t2130
  store double %t2131, ptr %v2132
  %t2133 = load double, ptr %v1957
  %t2134 = load double, ptr %v2116
  %t2135 = fcmp oge double %t2133, %t2134
  store i1 %t2135, ptr %v2136
  br i1 %t2135, label %rhs2137, label %done2138
rhs2137:
  %t2139 = load double, ptr %v1957
  %t2140 = load double, ptr %v2132
  %t2141 = fcmp olt double %t2139, %t2140
  store i1 %t2141, ptr %v2136
  br label %done2138
done2138:
  %t2142 = load i1, ptr %v2136
  store i1 %t2142, ptr %v2097
  br label %endif2098
else2102:
  br label %endif2098
endif2098:
  %t2144 = load i64, ptr %v1966
  %t2145 = icmp eq i64 %t2144, 2
  br i1 %t2145, label %then2146, label %else2147
then2146:
  %t2148 = load i64, ptr %v2094
  %t2149 = call i64 @"nv.t_sun_last"(i64 %t2148, i64 3)
  %t2150 = sitofp i64 %t2149 to double
  %t2151 = load double, ptr %v2096
  %t2152 = fmul double %t2150, %t2151
  %t2153 = call double @strtod(ptr @.s8, ptr null)
  %t2154 = fadd double %t2152, %t2153
  store double %t2154, ptr %v2116
  %t2155 = load i64, ptr %v2094
  %t2156 = call i64 @"nv.t_sun_last"(i64 %t2155, i64 10)
  %t2157 = sitofp i64 %t2156 to double
  %t2158 = load double, ptr %v2096
  %t2159 = fmul double %t2157, %t2158
  %t2160 = call double @strtod(ptr @.s8, ptr null)
  %t2161 = fadd double %t2159, %t2160
  store double %t2161, ptr %v2132
  %t2162 = load double, ptr %v1957
  %t2163 = load double, ptr %v2116
  %t2164 = fcmp oge double %t2162, %t2163
  store i1 %t2164, ptr %v2165
  br i1 %t2164, label %rhs2166, label %done2167
rhs2166:
  %t2168 = load double, ptr %v1957
  %t2169 = load double, ptr %v2132
  %t2170 = fcmp olt double %t2168, %t2169
  store i1 %t2170, ptr %v2165
  br label %done2167
done2167:
  %t2171 = load i1, ptr %v2165
  store i1 %t2171, ptr %v2097
  br label %endif2143
else2147:
  br label %endif2143
endif2143:
  %t2173 = load i64, ptr %v1966
  %t2174 = icmp eq i64 %t2173, 3
  br i1 %t2174, label %then2175, label %else2176
then2175:
  %t2177 = load i64, ptr %v2094
  %t2178 = call i64 @"nv.t_sun_nth"(i64 %t2177, i64 10, i64 1)
  %t2179 = sitofp i64 %t2178 to double
  %t2180 = load double, ptr %v2096
  %t2181 = fmul double %t2179, %t2180
  %t2182 = call double @strtod(ptr @.s150, ptr null)
  %t2183 = call double @strtod(ptr @.s8, ptr null)
  %t2184 = fmul double %t2182, %t2183
  %t2185 = fadd double %t2181, %t2184
  %t2186 = load double, ptr %v1965
  %t2187 = call double @strtod(ptr @.s8, ptr null)
  %t2188 = fmul double %t2186, %t2187
  %t2189 = fsub double %t2185, %t2188
  store double %t2189, ptr %v2116
  %t2190 = load i64, ptr %v2094
  %t2191 = call i64 @"nv.t_sun_nth"(i64 %t2190, i64 4, i64 1)
  %t2192 = sitofp i64 %t2191 to double
  %t2193 = load double, ptr %v2096
  %t2194 = fmul double %t2192, %t2193
  %t2195 = call double @strtod(ptr @.s150, ptr null)
  %t2196 = call double @strtod(ptr @.s8, ptr null)
  %t2197 = fmul double %t2195, %t2196
  %t2198 = fadd double %t2194, %t2197
  %t2199 = load double, ptr %v1965
  %t2200 = call double @strtod(ptr @.s8, ptr null)
  %t2201 = fmul double %t2199, %t2200
  %t2202 = fsub double %t2198, %t2201
  store double %t2202, ptr %v2132
  %t2203 = load double, ptr %v1957
  %t2204 = load double, ptr %v2116
  %t2205 = fcmp oge double %t2203, %t2204
  store i1 %t2205, ptr %v2206
  br i1 %t2205, label %done2208, label %rhs2207
rhs2207:
  %t2209 = load double, ptr %v1957
  %t2210 = load double, ptr %v2132
  %t2211 = fcmp olt double %t2209, %t2210
  store i1 %t2211, ptr %v2206
  br label %done2208
done2208:
  %t2212 = load i1, ptr %v2206
  store i1 %t2212, ptr %v2097
  br label %endif2172
else2176:
  br label %endif2172
endif2172:
  %t2214 = load i64, ptr %v1966
  %t2215 = icmp eq i64 %t2214, 4
  br i1 %t2215, label %then2216, label %else2217
then2216:
  %t2218 = load i64, ptr %v2094
  %t2219 = call i64 @"nv.t_sun_last"(i64 %t2218, i64 9)
  %t2220 = sitofp i64 %t2219 to double
  %t2221 = load double, ptr %v2096
  %t2222 = fmul double %t2220, %t2221
  %t2223 = call double @strtod(ptr @.s150, ptr null)
  %t2224 = call double @strtod(ptr @.s8, ptr null)
  %t2225 = fmul double %t2223, %t2224
  %t2226 = fadd double %t2222, %t2225
  %t2227 = load double, ptr %v1965
  %t2228 = call double @strtod(ptr @.s8, ptr null)
  %t2229 = fmul double %t2227, %t2228
  %t2230 = fsub double %t2226, %t2229
  store double %t2230, ptr %v2116
  %t2231 = load i64, ptr %v2094
  %t2232 = call i64 @"nv.t_sun_nth"(i64 %t2231, i64 4, i64 1)
  %t2233 = sitofp i64 %t2232 to double
  %t2234 = load double, ptr %v2096
  %t2235 = fmul double %t2233, %t2234
  %t2236 = call double @strtod(ptr @.s150, ptr null)
  %t2237 = call double @strtod(ptr @.s8, ptr null)
  %t2238 = fmul double %t2236, %t2237
  %t2239 = fadd double %t2235, %t2238
  %t2240 = load double, ptr %v1965
  %t2241 = call double @strtod(ptr @.s8, ptr null)
  %t2242 = fmul double %t2240, %t2241
  %t2243 = fsub double %t2239, %t2242
  store double %t2243, ptr %v2132
  %t2244 = load double, ptr %v1957
  %t2245 = load double, ptr %v2116
  %t2246 = fcmp oge double %t2244, %t2245
  store i1 %t2246, ptr %v2247
  br i1 %t2246, label %done2249, label %rhs2248
rhs2248:
  %t2250 = load double, ptr %v1957
  %t2251 = load double, ptr %v2132
  %t2252 = fcmp olt double %t2250, %t2251
  store i1 %t2252, ptr %v2247
  br label %done2249
done2249:
  %t2253 = load i1, ptr %v2247
  store i1 %t2253, ptr %v2097
  br label %endif2213
else2217:
  br label %endif2213
endif2213:
  %t2255 = load i1, ptr %v2097
  br i1 %t2255, label %then2256, label %else2257
then2256:
  %t2258 = load double, ptr %v1965
  %t2259 = call double @strtod(ptr @.s145, ptr null)
  %t2260 = fadd double %t2258, %t2259
  %t2261 = insertvalue { i8, double } undef, i8 1, 0
  %t2262 = insertvalue { i8, double } %t2261, double %t2260, 1
  ret { i8, double } %t2262
else2257:
  br label %endif2254
endif2254:
  %t2263 = load double, ptr %v1965
  %t2264 = insertvalue { i8, double } undef, i8 1, 0
  %t2265 = insertvalue { i8, double } %t2264, double %t2263, 1
  ret { i8, double } %t2265
}
define ptr @"nv.ask"(ptr %a0) {
entry:
  %v2266 = alloca ptr
  %v2274 = alloca { i8, ptr }
  %v2290 = alloca ptr
  store ptr %a0, ptr %v2266
  br label %start
start:
  %t2267 = load ptr, ptr %v2266
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr %t2267)
  call i32 @fflush(ptr null)
  %t2269 = call ptr @nv_readline()
  %t2270 = icmp ne ptr %t2269, null
  %t2271 = zext i1 %t2270 to i8
  %t2272 = insertvalue { i8, ptr } undef, i8 %t2271, 0
  %t2273 = insertvalue { i8, ptr } %t2272, ptr %t2269, 1
  store { i8, ptr } %t2273, ptr %v2274
  %t2276 = load { i8, ptr }, ptr %v2274
  %t2277 = extractvalue { i8, ptr } %t2276, 0
  %t2278 = icmp ne i8 %t2277, 0
  %t2279 = xor i1 %t2278, true
  br i1 %t2279, label %then2280, label %else2281
then2280:
  %t2283 = call ptr @__niv_cat(ptr @.s159, ptr @.s2)
  call void @__niv_crash(ptr %t2283)
  unreachable
else2281:
  br label %endif2275
endif2275:
  %t2284 = load { i8, ptr }, ptr %v2274
  %t2285 = extractvalue { i8, ptr } %t2284, 0
  %t2286 = icmp ne i8 %t2285, 0
  br i1 %t2286, label %unwok2287, label %unwbad2288
unwbad2288:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2287:
  %t2289 = extractvalue { i8, ptr } %t2284, 1
  store ptr %t2289, ptr %v2290
  br label %head2291
head2291:
  %t2294 = load ptr, ptr %v2290
  %t2295 = call i32 @nv_ends(ptr %t2294, ptr @.s161)
  %t2296 = icmp ne i32 %t2295, 0
  br i1 %t2296, label %body2292, label %done2293
body2292:
  %t2297 = load ptr, ptr %v2290
  %t2298 = load ptr, ptr %v2290
  %t2299 = call i64 @__niv_ulen(ptr %t2298)
  %t2301 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t2299, i64 1)
  %t2300 = extractvalue { i64, i1 } %t2301, 0
  %t2302 = extractvalue { i64, i1 } %t2301, 1
  br i1 %t2302, label %szbad2303, label %szok2304
szbad2303:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok2304:
  %t2305 = call ptr @nv_slice(ptr %t2297, i64 0, i64 %t2300)
  store ptr %t2305, ptr %v2290
  br label %head2291
done2293:
  %t2306 = load ptr, ptr %v2290
  ret ptr %t2306
}
define i64 @"nv.ask_int"(ptr %a0) {
entry:
  %v2307 = alloca ptr
  %v2313 = alloca ptr
  %v2316 = alloca ptr
  %v2318 = alloca { i8, i64, ptr }
  %v2320 = alloca { i8, i64, ptr }
  store ptr %a0, ptr %v2307
  br label %start
start:
  br label %head2308
head2308:
  br label %body2309
body2309:
  %t2311 = load ptr, ptr %v2307
  %t2312 = call ptr @"nv.ask"(ptr %t2311)
  store ptr %t2312, ptr %v2313
  %t2314 = load ptr, ptr %v2313
  %t2315 = call ptr @nv_trim_x(ptr %t2314, i32 1, i32 1)
  store ptr %t2315, ptr %v2316
  %t2317 = load ptr, ptr %v2316
  call void @nv_parse_int(ptr %v2318, ptr %t2317)
  %t2319 = load { i8, i64, ptr }, ptr %v2318
  store { i8, i64, ptr } %t2319, ptr %v2320
  %t2322 = load { i8, i64, ptr }, ptr %v2320
  %t2323 = extractvalue { i8, i64, ptr } %t2322, 0
  %t2324 = icmp ne i8 %t2323, 0
  br i1 %t2324, label %then2325, label %else2326
then2325:
  %t2327 = load { i8, i64, ptr }, ptr %v2320
  %t2328 = extractvalue { i8, i64, ptr } %t2327, 0
  %t2329 = icmp ne i8 %t2328, 0
  br i1 %t2329, label %unwok2330, label %unwbad2331
unwbad2331:
  %t2332 = extractvalue { i8, i64, ptr } %t2327, 2
  %t2333 = call ptr @__niv_cat(ptr @.s61, ptr %t2332)
  call void @__niv_crash(ptr %t2333)
  unreachable
unwok2330:
  %t2334 = extractvalue { i8, i64, ptr } %t2327, 1
  ret i64 %t2334
else2326:
  br label %endif2321
endif2321:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s162)
  call i32 @putchar(i32 10)
  br label %head2308
done2310:
  ret i64 0
}
define i64 @"nv.ask_u"(ptr %a0) {
entry:
  %v2336 = alloca ptr
  %v2342 = alloca ptr
  %v2345 = alloca ptr
  %v2347 = alloca { i8, i64, ptr }
  %v2349 = alloca { i8, i64, ptr }
  %v2354 = alloca i1
  store ptr %a0, ptr %v2336
  br label %start
start:
  br label %head2337
head2337:
  br label %body2338
body2338:
  %t2340 = load ptr, ptr %v2336
  %t2341 = call ptr @"nv.ask"(ptr %t2340)
  store ptr %t2341, ptr %v2342
  %t2343 = load ptr, ptr %v2342
  %t2344 = call ptr @nv_trim_x(ptr %t2343, i32 1, i32 1)
  store ptr %t2344, ptr %v2345
  %t2346 = load ptr, ptr %v2345
  call void @nv_parse_int(ptr %v2347, ptr %t2346)
  %t2348 = load { i8, i64, ptr }, ptr %v2347
  store { i8, i64, ptr } %t2348, ptr %v2349
  %t2351 = load { i8, i64, ptr }, ptr %v2349
  %t2352 = extractvalue { i8, i64, ptr } %t2351, 0
  %t2353 = icmp ne i8 %t2352, 0
  store i1 %t2353, ptr %v2354
  br i1 %t2353, label %rhs2355, label %done2356
rhs2355:
  %t2357 = load { i8, i64, ptr }, ptr %v2349
  %t2358 = extractvalue { i8, i64, ptr } %t2357, 0
  %t2359 = icmp ne i8 %t2358, 0
  br i1 %t2359, label %unwok2360, label %unwbad2361
unwbad2361:
  %t2362 = extractvalue { i8, i64, ptr } %t2357, 2
  %t2363 = call ptr @__niv_cat(ptr @.s61, ptr %t2362)
  call void @__niv_crash(ptr %t2363)
  unreachable
unwok2360:
  %t2364 = extractvalue { i8, i64, ptr } %t2357, 1
  %t2365 = icmp sge i64 %t2364, 0
  store i1 %t2365, ptr %v2354
  br label %done2356
done2356:
  %t2366 = load i1, ptr %v2354
  br i1 %t2366, label %then2367, label %else2368
then2367:
  %t2369 = load { i8, i64, ptr }, ptr %v2349
  %t2370 = extractvalue { i8, i64, ptr } %t2369, 0
  %t2371 = icmp ne i8 %t2370, 0
  br i1 %t2371, label %unwok2372, label %unwbad2373
unwbad2373:
  %t2374 = extractvalue { i8, i64, ptr } %t2369, 2
  %t2375 = call ptr @__niv_cat(ptr @.s61, ptr %t2374)
  call void @__niv_crash(ptr %t2375)
  unreachable
unwok2372:
  %t2376 = extractvalue { i8, i64, ptr } %t2369, 1
  ret i64 %t2376
else2368:
  br label %endif2350
endif2350:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s163)
  call i32 @putchar(i32 10)
  br label %head2337
done2339:
  ret i64 0
}
define double @"nv.ask_float"(ptr %a0) {
entry:
  %v2378 = alloca ptr
  %v2384 = alloca ptr
  %v2387 = alloca ptr
  %v2389 = alloca { i8, double, ptr }
  %v2391 = alloca { i8, double, ptr }
  store ptr %a0, ptr %v2378
  br label %start
start:
  br label %head2379
head2379:
  br label %body2380
body2380:
  %t2382 = load ptr, ptr %v2378
  %t2383 = call ptr @"nv.ask"(ptr %t2382)
  store ptr %t2383, ptr %v2384
  %t2385 = load ptr, ptr %v2384
  %t2386 = call ptr @nv_trim_x(ptr %t2385, i32 1, i32 1)
  store ptr %t2386, ptr %v2387
  %t2388 = load ptr, ptr %v2387
  call void @nv_parse_float(ptr %v2389, ptr %t2388)
  %t2390 = load { i8, double, ptr }, ptr %v2389
  store { i8, double, ptr } %t2390, ptr %v2391
  %t2393 = load { i8, double, ptr }, ptr %v2391
  %t2394 = extractvalue { i8, double, ptr } %t2393, 0
  %t2395 = icmp ne i8 %t2394, 0
  br i1 %t2395, label %then2396, label %else2397
then2396:
  %t2398 = load { i8, double, ptr }, ptr %v2391
  %t2399 = extractvalue { i8, double, ptr } %t2398, 0
  %t2400 = icmp ne i8 %t2399, 0
  br i1 %t2400, label %unwok2401, label %unwbad2402
unwbad2402:
  %t2403 = extractvalue { i8, double, ptr } %t2398, 2
  %t2404 = call ptr @__niv_cat(ptr @.s61, ptr %t2403)
  call void @__niv_crash(ptr %t2404)
  unreachable
unwok2401:
  %t2405 = extractvalue { i8, double, ptr } %t2398, 1
  ret double %t2405
else2397:
  br label %endif2392
endif2392:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s164)
  call i32 @putchar(i32 10)
  br label %head2379
done2381:
  %t2407 = call double @strtod(ptr @.s73, ptr null)
  ret double %t2407
}
define { i8, i32 } @"nv.t_one_char"(ptr %a0) {
entry:
  %v2408 = alloca ptr
  %v2410 = alloca %List
  %v2412 = alloca %List
  store ptr %a0, ptr %v2408
  br label %start
start:
  %t2409 = load ptr, ptr %v2408
  call void @nv_chars(ptr %v2410, ptr %t2409)
  %t2411 = load %List, ptr %v2410
  store %List %t2411, ptr %v2412
  %t2414 = load %List, ptr %v2412
  %t2415 = extractvalue %List %t2414, 0
  %t2416 = icmp eq i64 %t2415, 1
  br i1 %t2416, label %then2417, label %else2418
then2417:
  %t2419 = getelementptr %List, ptr %v2412, i32 0, i32 0
  %t2420 = load i64, ptr %t2419
  %t2421 = call i64 @__niv_idx(i64 %t2420, i64 0, ptr @.s4)
  %t2422 = getelementptr %List, ptr %v2412, i32 0, i32 2
  %t2423 = load ptr, ptr %t2422
  %t2424 = getelementptr i32, ptr %t2423, i64 %t2421
  %t2425 = load i32, ptr %t2424
  %t2426 = insertvalue { i8, i32 } undef, i8 1, 0
  %t2427 = insertvalue { i8, i32 } %t2426, i32 %t2425, 1
  ret { i8, i32 } %t2427
else2418:
  br label %endif2413
endif2413:
  %t2428 = insertvalue { i8, i32 } undef, i8 0, 0
  %t2429 = insertvalue { i8, i32 } %t2428, i32 0, 1
  ret { i8, i32 } %t2429
}
define { i8, i1 } @"nv.t_yes_no"(ptr %a0) {
entry:
  %v2430 = alloca ptr
  %v2433 = alloca ptr
  %v2436 = alloca ptr
  %v2438 = alloca %List
  %v2439 = alloca ptr
  %v2440 = alloca ptr
  %v2441 = alloca ptr
  %v2442 = alloca ptr
  %v2443 = alloca ptr
  %v2452 = alloca %List
  %v2453 = alloca ptr
  %v2454 = alloca ptr
  %v2455 = alloca ptr
  %v2456 = alloca ptr
  %v2457 = alloca ptr
  store ptr %a0, ptr %v2430
  br label %start
start:
  %t2431 = load ptr, ptr %v2430
  %t2432 = call ptr @nv_trim_x(ptr %t2431, i32 1, i32 1)
  store ptr %t2432, ptr %v2433
  %t2434 = load ptr, ptr %v2433
  %t2435 = call ptr @nv_lower(ptr %t2434)
  store ptr %t2435, ptr %v2436
  store %List zeroinitializer, ptr %v2438
  store ptr @.s165, ptr %v2439
  call void @__niv_push(ptr %v2438, ptr %v2439, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s166, ptr %v2440
  call void @__niv_push(ptr %v2438, ptr %v2440, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s167, ptr %v2441
  call void @__niv_push(ptr %v2438, ptr %v2441, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s168, ptr %v2442
  call void @__niv_push(ptr %v2438, ptr %v2442, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s169, ptr %v2443
  call void @__niv_push(ptr %v2438, ptr %v2443, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2444 = load %List, ptr %v2438
  %t2445 = load ptr, ptr %v2436
  %t2446 = call i1 @"has.String"(%List %t2444, ptr %t2445)
  br i1 %t2446, label %then2447, label %else2448
then2447:
  %t2449 = insertvalue { i8, i1 } undef, i8 1, 0
  %t2450 = insertvalue { i8, i1 } %t2449, i1 true, 1
  ret { i8, i1 } %t2450
else2448:
  br label %endif2437
endif2437:
  store %List zeroinitializer, ptr %v2452
  store ptr @.s170, ptr %v2453
  call void @__niv_push(ptr %v2452, ptr %v2453, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s171, ptr %v2454
  call void @__niv_push(ptr %v2452, ptr %v2454, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s172, ptr %v2455
  call void @__niv_push(ptr %v2452, ptr %v2455, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s173, ptr %v2456
  call void @__niv_push(ptr %v2452, ptr %v2456, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s11, ptr %v2457
  call void @__niv_push(ptr %v2452, ptr %v2457, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t2458 = load %List, ptr %v2452
  %t2459 = load ptr, ptr %v2436
  %t2460 = call i1 @"has.String"(%List %t2458, ptr %t2459)
  br i1 %t2460, label %then2461, label %else2462
then2461:
  %t2463 = insertvalue { i8, i1 } undef, i8 1, 0
  %t2464 = insertvalue { i8, i1 } %t2463, i1 false, 1
  ret { i8, i1 } %t2464
else2462:
  br label %endif2451
endif2451:
  %t2465 = insertvalue { i8, i1 } undef, i8 0, 0
  %t2466 = insertvalue { i8, i1 } %t2465, i1 false, 1
  ret { i8, i1 } %t2466
}
define i32 @"nv.ask_char"(ptr %a0) {
entry:
  %v2467 = alloca ptr
  %v2474 = alloca { i8, i32 }
  store ptr %a0, ptr %v2467
  br label %start
start:
  br label %head2468
head2468:
  br label %body2469
body2469:
  %t2471 = load ptr, ptr %v2467
  %t2472 = call ptr @"nv.ask"(ptr %t2471)
  %t2473 = call { i8, i32 } @"nv.t_one_char"(ptr %t2472)
  store { i8, i32 } %t2473, ptr %v2474
  %t2476 = load { i8, i32 }, ptr %v2474
  %t2477 = extractvalue { i8, i32 } %t2476, 0
  %t2478 = icmp ne i8 %t2477, 0
  br i1 %t2478, label %then2479, label %else2480
then2479:
  %t2481 = load { i8, i32 }, ptr %v2474
  %t2482 = extractvalue { i8, i32 } %t2481, 0
  %t2483 = icmp ne i8 %t2482, 0
  br i1 %t2483, label %unwok2484, label %unwbad2485
unwbad2485:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2484:
  %t2486 = extractvalue { i8, i32 } %t2481, 1
  ret i32 %t2486
else2480:
  br label %endif2475
endif2475:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s174)
  call i32 @putchar(i32 10)
  br label %head2468
done2470:
  ret i32 32
}
define i1 @"nv.ask_bool"(ptr %a0) {
entry:
  %v2488 = alloca ptr
  %v2495 = alloca { i8, i1 }
  store ptr %a0, ptr %v2488
  br label %start
start:
  br label %head2489
head2489:
  br label %body2490
body2490:
  %t2492 = load ptr, ptr %v2488
  %t2493 = call ptr @"nv.ask"(ptr %t2492)
  %t2494 = call { i8, i1 } @"nv.t_yes_no"(ptr %t2493)
  store { i8, i1 } %t2494, ptr %v2495
  %t2497 = load { i8, i1 }, ptr %v2495
  %t2498 = extractvalue { i8, i1 } %t2497, 0
  %t2499 = icmp ne i8 %t2498, 0
  br i1 %t2499, label %then2500, label %else2501
then2500:
  %t2502 = load { i8, i1 }, ptr %v2495
  %t2503 = extractvalue { i8, i1 } %t2502, 0
  %t2504 = icmp ne i8 %t2503, 0
  br i1 %t2504, label %unwok2505, label %unwbad2506
unwbad2506:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2505:
  %t2507 = extractvalue { i8, i1 } %t2502, 1
  ret i1 %t2507
else2501:
  br label %endif2496
endif2496:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s175)
  call i32 @putchar(i32 10)
  br label %head2489
done2491:
  ret i1 false
}
define { i8, ptr } @"nv.said_raw"(ptr %a0, ptr %a1) {
entry:
  %v2509 = alloca ptr
  %v2510 = alloca ptr
  %v2513 = alloca ptr
  %v2517 = alloca ptr
  %v2522 = alloca ptr
  store ptr %a0, ptr %v2509
  store ptr %a1, ptr %v2510
  br label %start
start:
  %t2511 = load ptr, ptr %v2509
  %t2512 = call ptr @"nv.ask"(ptr %t2511)
  store ptr %t2512, ptr %v2513
  %t2515 = load ptr, ptr %v2513
  %t2516 = call ptr @nv_trim_x(ptr %t2515, i32 1, i32 1)
  store ptr %t2516, ptr %v2517
  %t2518 = load ptr, ptr %v2517
  %t2519 = call ptr @nv_lower(ptr %t2518)
  %t2520 = load ptr, ptr %v2510
  %t2521 = call ptr @nv_trim_x(ptr %t2520, i32 1, i32 1)
  store ptr %t2521, ptr %v2522
  %t2523 = load ptr, ptr %v2522
  %t2524 = call ptr @nv_lower(ptr %t2523)
  %t2526 = call i32 @strcmp(ptr %t2519, ptr %t2524)
  %t2525 = icmp eq i32 %t2526, 0
  br i1 %t2525, label %then2527, label %else2528
then2527:
  %t2529 = insertvalue { i8, ptr } undef, i8 0, 0
  %t2530 = insertvalue { i8, ptr } %t2529, ptr @.s2, 1
  ret { i8, ptr } %t2530
else2528:
  br label %endif2514
endif2514:
  %t2531 = load ptr, ptr %v2513
  %t2532 = insertvalue { i8, ptr } undef, i8 1, 0
  %t2533 = insertvalue { i8, ptr } %t2532, ptr %t2531, 1
  ret { i8, ptr } %t2533
}
define { i8, ptr } @"nv.said_opt_text"(ptr %a0, ptr %a1) {
entry:
  %v2534 = alloca ptr
  %v2535 = alloca ptr
  store ptr %a0, ptr %v2534
  store ptr %a1, ptr %v2535
  br label %start
start:
  %t2536 = load ptr, ptr %v2534
  %t2537 = load ptr, ptr %v2535
  %t2538 = call { i8, ptr } @"nv.said_raw"(ptr %t2536, ptr %t2537)
  ret { i8, ptr } %t2538
}
define { i8, i64 } @"nv.said_opt_int"(ptr %a0, ptr %a1) {
entry:
  %v2539 = alloca ptr
  %v2540 = alloca ptr
  %v2547 = alloca { i8, ptr }
  %v2563 = alloca ptr
  %v2566 = alloca ptr
  %v2568 = alloca { i8, i64, ptr }
  %v2570 = alloca { i8, i64, ptr }
  store ptr %a0, ptr %v2539
  store ptr %a1, ptr %v2540
  br label %start
start:
  br label %head2541
head2541:
  br label %body2542
body2542:
  %t2544 = load ptr, ptr %v2539
  %t2545 = load ptr, ptr %v2540
  %t2546 = call { i8, ptr } @"nv.said_raw"(ptr %t2544, ptr %t2545)
  store { i8, ptr } %t2546, ptr %v2547
  %t2549 = load { i8, ptr }, ptr %v2547
  %t2550 = extractvalue { i8, ptr } %t2549, 0
  %t2551 = icmp ne i8 %t2550, 0
  %t2552 = xor i1 %t2551, true
  br i1 %t2552, label %then2553, label %else2554
then2553:
  %t2555 = insertvalue { i8, i64 } undef, i8 0, 0
  %t2556 = insertvalue { i8, i64 } %t2555, i64 0, 1
  ret { i8, i64 } %t2556
else2554:
  br label %endif2548
endif2548:
  %t2557 = load { i8, ptr }, ptr %v2547
  %t2558 = extractvalue { i8, ptr } %t2557, 0
  %t2559 = icmp ne i8 %t2558, 0
  br i1 %t2559, label %unwok2560, label %unwbad2561
unwbad2561:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2560:
  %t2562 = extractvalue { i8, ptr } %t2557, 1
  store ptr %t2562, ptr %v2563
  %t2564 = load ptr, ptr %v2563
  %t2565 = call ptr @nv_trim_x(ptr %t2564, i32 1, i32 1)
  store ptr %t2565, ptr %v2566
  %t2567 = load ptr, ptr %v2566
  call void @nv_parse_int(ptr %v2568, ptr %t2567)
  %t2569 = load { i8, i64, ptr }, ptr %v2568
  store { i8, i64, ptr } %t2569, ptr %v2570
  %t2572 = load { i8, i64, ptr }, ptr %v2570
  %t2573 = extractvalue { i8, i64, ptr } %t2572, 0
  %t2574 = icmp ne i8 %t2573, 0
  br i1 %t2574, label %then2575, label %else2576
then2575:
  %t2577 = load { i8, i64, ptr }, ptr %v2570
  %t2578 = extractvalue { i8, i64, ptr } %t2577, 0
  %t2579 = icmp ne i8 %t2578, 0
  br i1 %t2579, label %unwok2580, label %unwbad2581
unwbad2581:
  %t2582 = extractvalue { i8, i64, ptr } %t2577, 2
  %t2583 = call ptr @__niv_cat(ptr @.s61, ptr %t2582)
  call void @__niv_crash(ptr %t2583)
  unreachable
unwok2580:
  %t2584 = extractvalue { i8, i64, ptr } %t2577, 1
  %t2585 = insertvalue { i8, i64 } undef, i8 1, 0
  %t2586 = insertvalue { i8, i64 } %t2585, i64 %t2584, 1
  ret { i8, i64 } %t2586
else2576:
  br label %endif2571
endif2571:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s162)
  call i32 @putchar(i32 10)
  br label %head2541
done2543:
  %t2588 = insertvalue { i8, i64 } undef, i8 0, 0
  %t2589 = insertvalue { i8, i64 } %t2588, i64 0, 1
  ret { i8, i64 } %t2589
}
define { i8, i64 } @"nv.said_opt_u"(ptr %a0, ptr %a1) {
entry:
  %v2590 = alloca ptr
  %v2591 = alloca ptr
  %v2598 = alloca { i8, ptr }
  %v2614 = alloca ptr
  %v2617 = alloca ptr
  %v2619 = alloca { i8, i64, ptr }
  %v2621 = alloca { i8, i64, ptr }
  %v2626 = alloca i1
  store ptr %a0, ptr %v2590
  store ptr %a1, ptr %v2591
  br label %start
start:
  br label %head2592
head2592:
  br label %body2593
body2593:
  %t2595 = load ptr, ptr %v2590
  %t2596 = load ptr, ptr %v2591
  %t2597 = call { i8, ptr } @"nv.said_raw"(ptr %t2595, ptr %t2596)
  store { i8, ptr } %t2597, ptr %v2598
  %t2600 = load { i8, ptr }, ptr %v2598
  %t2601 = extractvalue { i8, ptr } %t2600, 0
  %t2602 = icmp ne i8 %t2601, 0
  %t2603 = xor i1 %t2602, true
  br i1 %t2603, label %then2604, label %else2605
then2604:
  %t2606 = insertvalue { i8, i64 } undef, i8 0, 0
  %t2607 = insertvalue { i8, i64 } %t2606, i64 0, 1
  ret { i8, i64 } %t2607
else2605:
  br label %endif2599
endif2599:
  %t2608 = load { i8, ptr }, ptr %v2598
  %t2609 = extractvalue { i8, ptr } %t2608, 0
  %t2610 = icmp ne i8 %t2609, 0
  br i1 %t2610, label %unwok2611, label %unwbad2612
unwbad2612:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2611:
  %t2613 = extractvalue { i8, ptr } %t2608, 1
  store ptr %t2613, ptr %v2614
  %t2615 = load ptr, ptr %v2614
  %t2616 = call ptr @nv_trim_x(ptr %t2615, i32 1, i32 1)
  store ptr %t2616, ptr %v2617
  %t2618 = load ptr, ptr %v2617
  call void @nv_parse_int(ptr %v2619, ptr %t2618)
  %t2620 = load { i8, i64, ptr }, ptr %v2619
  store { i8, i64, ptr } %t2620, ptr %v2621
  %t2623 = load { i8, i64, ptr }, ptr %v2621
  %t2624 = extractvalue { i8, i64, ptr } %t2623, 0
  %t2625 = icmp ne i8 %t2624, 0
  store i1 %t2625, ptr %v2626
  br i1 %t2625, label %rhs2627, label %done2628
rhs2627:
  %t2629 = load { i8, i64, ptr }, ptr %v2621
  %t2630 = extractvalue { i8, i64, ptr } %t2629, 0
  %t2631 = icmp ne i8 %t2630, 0
  br i1 %t2631, label %unwok2632, label %unwbad2633
unwbad2633:
  %t2634 = extractvalue { i8, i64, ptr } %t2629, 2
  %t2635 = call ptr @__niv_cat(ptr @.s61, ptr %t2634)
  call void @__niv_crash(ptr %t2635)
  unreachable
unwok2632:
  %t2636 = extractvalue { i8, i64, ptr } %t2629, 1
  %t2637 = icmp sge i64 %t2636, 0
  store i1 %t2637, ptr %v2626
  br label %done2628
done2628:
  %t2638 = load i1, ptr %v2626
  br i1 %t2638, label %then2639, label %else2640
then2639:
  %t2641 = load { i8, i64, ptr }, ptr %v2621
  %t2642 = extractvalue { i8, i64, ptr } %t2641, 0
  %t2643 = icmp ne i8 %t2642, 0
  br i1 %t2643, label %unwok2644, label %unwbad2645
unwbad2645:
  %t2646 = extractvalue { i8, i64, ptr } %t2641, 2
  %t2647 = call ptr @__niv_cat(ptr @.s61, ptr %t2646)
  call void @__niv_crash(ptr %t2647)
  unreachable
unwok2644:
  %t2648 = extractvalue { i8, i64, ptr } %t2641, 1
  %t2649 = insertvalue { i8, i64 } undef, i8 1, 0
  %t2650 = insertvalue { i8, i64 } %t2649, i64 %t2648, 1
  ret { i8, i64 } %t2650
else2640:
  br label %endif2622
endif2622:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s163)
  call i32 @putchar(i32 10)
  br label %head2592
done2594:
  %t2652 = insertvalue { i8, i64 } undef, i8 0, 0
  %t2653 = insertvalue { i8, i64 } %t2652, i64 0, 1
  ret { i8, i64 } %t2653
}
define { i8, double } @"nv.said_opt_float"(ptr %a0, ptr %a1) {
entry:
  %v2654 = alloca ptr
  %v2655 = alloca ptr
  %v2662 = alloca { i8, ptr }
  %v2678 = alloca ptr
  %v2681 = alloca ptr
  %v2683 = alloca { i8, double, ptr }
  %v2685 = alloca { i8, double, ptr }
  store ptr %a0, ptr %v2654
  store ptr %a1, ptr %v2655
  br label %start
start:
  br label %head2656
head2656:
  br label %body2657
body2657:
  %t2659 = load ptr, ptr %v2654
  %t2660 = load ptr, ptr %v2655
  %t2661 = call { i8, ptr } @"nv.said_raw"(ptr %t2659, ptr %t2660)
  store { i8, ptr } %t2661, ptr %v2662
  %t2664 = load { i8, ptr }, ptr %v2662
  %t2665 = extractvalue { i8, ptr } %t2664, 0
  %t2666 = icmp ne i8 %t2665, 0
  %t2667 = xor i1 %t2666, true
  br i1 %t2667, label %then2668, label %else2669
then2668:
  %t2670 = insertvalue { i8, double } undef, i8 0, 0
  %t2671 = insertvalue { i8, double } %t2670, double 0.0, 1
  ret { i8, double } %t2671
else2669:
  br label %endif2663
endif2663:
  %t2672 = load { i8, ptr }, ptr %v2662
  %t2673 = extractvalue { i8, ptr } %t2672, 0
  %t2674 = icmp ne i8 %t2673, 0
  br i1 %t2674, label %unwok2675, label %unwbad2676
unwbad2676:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2675:
  %t2677 = extractvalue { i8, ptr } %t2672, 1
  store ptr %t2677, ptr %v2678
  %t2679 = load ptr, ptr %v2678
  %t2680 = call ptr @nv_trim_x(ptr %t2679, i32 1, i32 1)
  store ptr %t2680, ptr %v2681
  %t2682 = load ptr, ptr %v2681
  call void @nv_parse_float(ptr %v2683, ptr %t2682)
  %t2684 = load { i8, double, ptr }, ptr %v2683
  store { i8, double, ptr } %t2684, ptr %v2685
  %t2687 = load { i8, double, ptr }, ptr %v2685
  %t2688 = extractvalue { i8, double, ptr } %t2687, 0
  %t2689 = icmp ne i8 %t2688, 0
  br i1 %t2689, label %then2690, label %else2691
then2690:
  %t2692 = load { i8, double, ptr }, ptr %v2685
  %t2693 = extractvalue { i8, double, ptr } %t2692, 0
  %t2694 = icmp ne i8 %t2693, 0
  br i1 %t2694, label %unwok2695, label %unwbad2696
unwbad2696:
  %t2697 = extractvalue { i8, double, ptr } %t2692, 2
  %t2698 = call ptr @__niv_cat(ptr @.s61, ptr %t2697)
  call void @__niv_crash(ptr %t2698)
  unreachable
unwok2695:
  %t2699 = extractvalue { i8, double, ptr } %t2692, 1
  %t2700 = insertvalue { i8, double } undef, i8 1, 0
  %t2701 = insertvalue { i8, double } %t2700, double %t2699, 1
  ret { i8, double } %t2701
else2691:
  br label %endif2686
endif2686:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s164)
  call i32 @putchar(i32 10)
  br label %head2656
done2658:
  %t2703 = insertvalue { i8, double } undef, i8 0, 0
  %t2704 = insertvalue { i8, double } %t2703, double 0.0, 1
  ret { i8, double } %t2704
}
define { i8, i32 } @"nv.said_opt_char"(ptr %a0, ptr %a1) {
entry:
  %v2705 = alloca ptr
  %v2706 = alloca ptr
  %v2713 = alloca { i8, ptr }
  %v2730 = alloca { i8, i32 }
  store ptr %a0, ptr %v2705
  store ptr %a1, ptr %v2706
  br label %start
start:
  br label %head2707
head2707:
  br label %body2708
body2708:
  %t2710 = load ptr, ptr %v2705
  %t2711 = load ptr, ptr %v2706
  %t2712 = call { i8, ptr } @"nv.said_raw"(ptr %t2710, ptr %t2711)
  store { i8, ptr } %t2712, ptr %v2713
  %t2715 = load { i8, ptr }, ptr %v2713
  %t2716 = extractvalue { i8, ptr } %t2715, 0
  %t2717 = icmp ne i8 %t2716, 0
  %t2718 = xor i1 %t2717, true
  br i1 %t2718, label %then2719, label %else2720
then2719:
  %t2721 = insertvalue { i8, i32 } undef, i8 0, 0
  %t2722 = insertvalue { i8, i32 } %t2721, i32 0, 1
  ret { i8, i32 } %t2722
else2720:
  br label %endif2714
endif2714:
  %t2723 = load { i8, ptr }, ptr %v2713
  %t2724 = extractvalue { i8, ptr } %t2723, 0
  %t2725 = icmp ne i8 %t2724, 0
  br i1 %t2725, label %unwok2726, label %unwbad2727
unwbad2727:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2726:
  %t2728 = extractvalue { i8, ptr } %t2723, 1
  %t2729 = call { i8, i32 } @"nv.t_one_char"(ptr %t2728)
  store { i8, i32 } %t2729, ptr %v2730
  %t2732 = load { i8, i32 }, ptr %v2730
  %t2733 = extractvalue { i8, i32 } %t2732, 0
  %t2734 = icmp ne i8 %t2733, 0
  br i1 %t2734, label %then2735, label %else2736
then2735:
  %t2737 = load { i8, i32 }, ptr %v2730
  ret { i8, i32 } %t2737
else2736:
  br label %endif2731
endif2731:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s174)
  call i32 @putchar(i32 10)
  br label %head2707
done2709:
  %t2739 = insertvalue { i8, i32 } undef, i8 0, 0
  %t2740 = insertvalue { i8, i32 } %t2739, i32 0, 1
  ret { i8, i32 } %t2740
}
define { i8, i1 } @"nv.said_opt_bool"(ptr %a0, ptr %a1) {
entry:
  %v2741 = alloca ptr
  %v2742 = alloca ptr
  %v2749 = alloca { i8, ptr }
  %v2766 = alloca { i8, i1 }
  store ptr %a0, ptr %v2741
  store ptr %a1, ptr %v2742
  br label %start
start:
  br label %head2743
head2743:
  br label %body2744
body2744:
  %t2746 = load ptr, ptr %v2741
  %t2747 = load ptr, ptr %v2742
  %t2748 = call { i8, ptr } @"nv.said_raw"(ptr %t2746, ptr %t2747)
  store { i8, ptr } %t2748, ptr %v2749
  %t2751 = load { i8, ptr }, ptr %v2749
  %t2752 = extractvalue { i8, ptr } %t2751, 0
  %t2753 = icmp ne i8 %t2752, 0
  %t2754 = xor i1 %t2753, true
  br i1 %t2754, label %then2755, label %else2756
then2755:
  %t2757 = insertvalue { i8, i1 } undef, i8 0, 0
  %t2758 = insertvalue { i8, i1 } %t2757, i1 false, 1
  ret { i8, i1 } %t2758
else2756:
  br label %endif2750
endif2750:
  %t2759 = load { i8, ptr }, ptr %v2749
  %t2760 = extractvalue { i8, ptr } %t2759, 0
  %t2761 = icmp ne i8 %t2760, 0
  br i1 %t2761, label %unwok2762, label %unwbad2763
unwbad2763:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2762:
  %t2764 = extractvalue { i8, ptr } %t2759, 1
  %t2765 = call { i8, i1 } @"nv.t_yes_no"(ptr %t2764)
  store { i8, i1 } %t2765, ptr %v2766
  %t2768 = load { i8, i1 }, ptr %v2766
  %t2769 = extractvalue { i8, i1 } %t2768, 0
  %t2770 = icmp ne i8 %t2769, 0
  br i1 %t2770, label %then2771, label %else2772
then2771:
  %t2773 = load { i8, i1 }, ptr %v2766
  ret { i8, i1 } %t2773
else2772:
  br label %endif2767
endif2767:
  call i32 (ptr, ...) @printf(ptr @.fmt_s, ptr @.s175)
  call i32 @putchar(i32 10)
  br label %head2743
done2745:
  %t2775 = insertvalue { i8, i1 } undef, i8 0, 0
  %t2776 = insertvalue { i8, i1 } %t2775, i1 false, 1
  ret { i8, i1 } %t2776
}
define { i8, ptr } @"nv.stdin_read_line"() {
entry:
  %v2782 = alloca { i8, ptr }
  %v2798 = alloca ptr
  br label %start
start:
  %t2777 = call ptr @nv_readline()
  %t2778 = icmp ne ptr %t2777, null
  %t2779 = zext i1 %t2778 to i8
  %t2780 = insertvalue { i8, ptr } undef, i8 %t2779, 0
  %t2781 = insertvalue { i8, ptr } %t2780, ptr %t2777, 1
  store { i8, ptr } %t2781, ptr %v2782
  %t2784 = load { i8, ptr }, ptr %v2782
  %t2785 = extractvalue { i8, ptr } %t2784, 0
  %t2786 = icmp ne i8 %t2785, 0
  %t2787 = xor i1 %t2786, true
  br i1 %t2787, label %then2788, label %else2789
then2788:
  %t2790 = insertvalue { i8, ptr } undef, i8 0, 0
  %t2791 = insertvalue { i8, ptr } %t2790, ptr @.s2, 1
  ret { i8, ptr } %t2791
else2789:
  br label %endif2783
endif2783:
  %t2792 = load { i8, ptr }, ptr %v2782
  %t2793 = extractvalue { i8, ptr } %t2792, 0
  %t2794 = icmp ne i8 %t2793, 0
  br i1 %t2794, label %unwok2795, label %unwbad2796
unwbad2796:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok2795:
  %t2797 = extractvalue { i8, ptr } %t2792, 1
  store ptr %t2797, ptr %v2798
  br label %head2799
head2799:
  %t2802 = load ptr, ptr %v2798
  %t2803 = call i32 @nv_ends(ptr %t2802, ptr @.s161)
  %t2804 = icmp ne i32 %t2803, 0
  br i1 %t2804, label %body2800, label %done2801
body2800:
  %t2805 = load ptr, ptr %v2798
  %t2806 = load ptr, ptr %v2798
  %t2807 = call i64 @__niv_ulen(ptr %t2806)
  %t2809 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t2807, i64 1)
  %t2808 = extractvalue { i64, i1 } %t2809, 0
  %t2810 = extractvalue { i64, i1 } %t2809, 1
  br i1 %t2810, label %szbad2811, label %szok2812
szbad2811:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok2812:
  %t2813 = call ptr @nv_slice(ptr %t2805, i64 0, i64 %t2808)
  store ptr %t2813, ptr %v2798
  br label %head2799
done2801:
  %t2814 = load ptr, ptr %v2798
  %t2815 = insertvalue { i8, ptr } undef, i8 1, 0
  %t2816 = insertvalue { i8, ptr } %t2815, ptr %t2814, 1
  ret { i8, ptr } %t2816
}
define ptr @"nv.stdin_read_all"() {
entry:
  br label %start
start:
  %t2817 = call ptr @nv_readall()
  ret ptr %t2817
}
define %List @"nv.stdin_lines"() {
entry:
  %v2819 = alloca ptr
  %v2821 = alloca %List
  br label %start
start:
  %t2818 = call ptr @nv_readall()
  store ptr %t2818, ptr %v2819
  %t2820 = load ptr, ptr %v2819
  call void @nv_lines(ptr %v2821, ptr %t2820)
  %t2822 = load %List, ptr %v2821
  ret %List %t2822
}
define i64 @"nv.product_int"(%List %a0) {
entry:
  %v2823 = alloca %List
  %v2824 = alloca i64
  %v2828 = alloca i64
  %v2837 = alloca i64
  store %List %a0, ptr %v2823
  br label %start
start:
  store i64 1, ptr %v2824
  %t2825 = load %List, ptr %v2823
  %t2826 = extractvalue %List %t2825, 0
  %t2827 = extractvalue %List %t2825, 2
  store i64 0, ptr %v2828
  br label %fhead2829
fhead2829:
  %t2833 = load i64, ptr %v2828
  %t2834 = icmp slt i64 %t2833, %t2826
  br i1 %t2834, label %fbody2830, label %fdone2832
fbody2830:
  %t2835 = getelementptr i64, ptr %t2827, i64 %t2833
  %t2836 = load i64, ptr %t2835
  store i64 %t2836, ptr %v2837
  %t2838 = load i64, ptr %v2824
  %t2839 = load i64, ptr %v2837
  %t2841 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t2838, i64 %t2839)
  %t2840 = extractvalue { i64, i1 } %t2841, 0
  %t2842 = extractvalue { i64, i1 } %t2841, 1
  br i1 %t2842, label %szbad2843, label %szok2844
szbad2843:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok2844:
  store i64 %t2840, ptr %v2824
  br label %fstep2831
fstep2831:
  %t2845 = load i64, ptr %v2828
  %t2846 = add i64 %t2845, 1
  store i64 %t2846, ptr %v2828
  br label %fhead2829
fdone2832:
  %t2847 = load i64, ptr %v2824
  ret i64 %t2847
}
define double @"nv.product_float"(%List %a0) {
entry:
  %v2848 = alloca %List
  %v2850 = alloca double
  %v2854 = alloca i64
  %v2863 = alloca double
  store %List %a0, ptr %v2848
  br label %start
start:
  %t2849 = call double @strtod(ptr @.s145, ptr null)
  store double %t2849, ptr %v2850
  %t2851 = load %List, ptr %v2848
  %t2852 = extractvalue %List %t2851, 0
  %t2853 = extractvalue %List %t2851, 2
  store i64 0, ptr %v2854
  br label %fhead2855
fhead2855:
  %t2859 = load i64, ptr %v2854
  %t2860 = icmp slt i64 %t2859, %t2852
  br i1 %t2860, label %fbody2856, label %fdone2858
fbody2856:
  %t2861 = getelementptr double, ptr %t2853, i64 %t2859
  %t2862 = load double, ptr %t2861
  store double %t2862, ptr %v2863
  %t2864 = load double, ptr %v2850
  %t2865 = load double, ptr %v2863
  %t2866 = fmul double %t2864, %t2865
  store double %t2866, ptr %v2850
  br label %fstep2857
fstep2857:
  %t2867 = load i64, ptr %v2854
  %t2868 = add i64 %t2867, 1
  store i64 %t2868, ptr %v2854
  br label %fhead2855
fdone2858:
  %t2869 = load double, ptr %v2850
  ret double %t2869
}
define double @"nv.average_int"(%List %a0) {
entry:
  %v2870 = alloca %List
  %v2880 = alloca double
  %v2884 = alloca i64
  %v2893 = alloca i64
  store %List %a0, ptr %v2870
  br label %start
start:
  %t2872 = load %List, ptr %v2870
  %t2873 = extractvalue %List %t2872, 0
  %t2874 = icmp eq i64 %t2873, 0
  br i1 %t2874, label %then2875, label %else2876
then2875:
  %t2878 = call ptr @__niv_cat(ptr @.s176, ptr @.s2)
  call void @__niv_crash(ptr %t2878)
  unreachable
else2876:
  br label %endif2871
endif2871:
  %t2879 = call double @strtod(ptr @.s73, ptr null)
  store double %t2879, ptr %v2880
  %t2881 = load %List, ptr %v2870
  %t2882 = extractvalue %List %t2881, 0
  %t2883 = extractvalue %List %t2881, 2
  store i64 0, ptr %v2884
  br label %fhead2885
fhead2885:
  %t2889 = load i64, ptr %v2884
  %t2890 = icmp slt i64 %t2889, %t2882
  br i1 %t2890, label %fbody2886, label %fdone2888
fbody2886:
  %t2891 = getelementptr i64, ptr %t2883, i64 %t2889
  %t2892 = load i64, ptr %t2891
  store i64 %t2892, ptr %v2893
  %t2894 = load double, ptr %v2880
  %t2895 = load i64, ptr %v2893
  %t2896 = sitofp i64 %t2895 to double
  %t2897 = fadd double %t2894, %t2896
  store double %t2897, ptr %v2880
  br label %fstep2887
fstep2887:
  %t2898 = load i64, ptr %v2884
  %t2899 = add i64 %t2898, 1
  store i64 %t2899, ptr %v2884
  br label %fhead2885
fdone2888:
  %t2900 = load double, ptr %v2880
  %t2901 = load %List, ptr %v2870
  %t2902 = extractvalue %List %t2901, 0
  %t2903 = sitofp i64 %t2902 to double
  %t2904 = fdiv double %t2900, %t2903
  ret double %t2904
}
define double @"nv.average_float"(%List %a0) {
entry:
  %v2905 = alloca %List
  %v2915 = alloca double
  %v2919 = alloca i64
  %v2928 = alloca double
  store %List %a0, ptr %v2905
  br label %start
start:
  %t2907 = load %List, ptr %v2905
  %t2908 = extractvalue %List %t2907, 0
  %t2909 = icmp eq i64 %t2908, 0
  br i1 %t2909, label %then2910, label %else2911
then2910:
  %t2913 = call ptr @__niv_cat(ptr @.s176, ptr @.s2)
  call void @__niv_crash(ptr %t2913)
  unreachable
else2911:
  br label %endif2906
endif2906:
  %t2914 = call double @strtod(ptr @.s73, ptr null)
  store double %t2914, ptr %v2915
  %t2916 = load %List, ptr %v2905
  %t2917 = extractvalue %List %t2916, 0
  %t2918 = extractvalue %List %t2916, 2
  store i64 0, ptr %v2919
  br label %fhead2920
fhead2920:
  %t2924 = load i64, ptr %v2919
  %t2925 = icmp slt i64 %t2924, %t2917
  br i1 %t2925, label %fbody2921, label %fdone2923
fbody2921:
  %t2926 = getelementptr double, ptr %t2918, i64 %t2924
  %t2927 = load double, ptr %t2926
  store double %t2927, ptr %v2928
  %t2929 = load double, ptr %v2915
  %t2930 = load double, ptr %v2928
  %t2931 = fadd double %t2929, %t2930
  store double %t2931, ptr %v2915
  br label %fstep2922
fstep2922:
  %t2932 = load i64, ptr %v2919
  %t2933 = add i64 %t2932, 1
  store i64 %t2933, ptr %v2919
  br label %fhead2920
fdone2923:
  %t2934 = load double, ptr %v2915
  %t2935 = load %List, ptr %v2905
  %t2936 = extractvalue %List %t2935, 0
  %t2937 = sitofp i64 %t2936 to double
  %t2938 = fdiv double %t2934, %t2937
  ret double %t2938
}
define ptr @"nv.fmt_exp"(ptr %a0, i1 %a1) {
entry:
  %v2939 = alloca ptr
  %v2940 = alloca i1
  %v2942 = alloca ptr
  %v2943 = alloca ptr
  %v2955 = alloca %List
  %v2957 = alloca %List
  %v2965 = alloca ptr
  %v2966 = alloca ptr
  %v2983 = alloca ptr
  %v2991 = alloca i64
  %v2998 = alloca i1
  %v3021 = alloca i1
  %v3045 = alloca ptr
  %v3059 = alloca ptr
  store ptr %a0, ptr %v2939
  store i1 %a1, ptr %v2940
  br label %start
start:
  %t2941 = load ptr, ptr %v2939
  store ptr %t2941, ptr %v2942
  store ptr @.s2, ptr %v2943
  %t2945 = load ptr, ptr %v2942
  %t2946 = call i32 @nv_starts(ptr %t2945, ptr @.s67)
  %t2947 = icmp ne i32 %t2946, 0
  br i1 %t2947, label %then2948, label %else2949
then2948:
  store ptr @.s67, ptr %v2943
  %t2950 = load ptr, ptr %v2942
  %t2951 = load ptr, ptr %v2942
  %t2952 = call i64 @__niv_ulen(ptr %t2951)
  %t2953 = call ptr @nv_slice(ptr %t2950, i64 1, i64 %t2952)
  store ptr %t2953, ptr %v2942
  br label %endif2944
else2949:
  br label %endif2944
endif2944:
  %t2954 = load ptr, ptr %v2942
  call void @nv_split(ptr %v2955, ptr %t2954, ptr @.s179)
  %t2956 = load %List, ptr %v2955
  store %List %t2956, ptr %v2957
  %t2958 = getelementptr %List, ptr %v2957, i32 0, i32 0
  %t2959 = load i64, ptr %t2958
  %t2960 = call i64 @__niv_idx(i64 %t2959, i64 0, ptr @.s180)
  %t2961 = getelementptr %List, ptr %v2957, i32 0, i32 2
  %t2962 = load ptr, ptr %t2961
  %t2963 = getelementptr ptr, ptr %t2962, i64 %t2960
  %t2964 = load ptr, ptr %t2963
  store ptr %t2964, ptr %v2965
  store ptr @.s2, ptr %v2966
  %t2968 = load %List, ptr %v2957
  %t2969 = extractvalue %List %t2968, 0
  %t2970 = icmp sgt i64 %t2969, 1
  br i1 %t2970, label %then2971, label %else2972
then2971:
  %t2973 = getelementptr %List, ptr %v2957, i32 0, i32 0
  %t2974 = load i64, ptr %t2973
  %t2975 = call i64 @__niv_idx(i64 %t2974, i64 1, ptr @.s180)
  %t2976 = getelementptr %List, ptr %v2957, i32 0, i32 2
  %t2977 = load ptr, ptr %t2976
  %t2978 = getelementptr ptr, ptr %t2977, i64 %t2975
  %t2979 = load ptr, ptr %t2978
  store ptr %t2979, ptr %v2966
  br label %endif2967
else2972:
  br label %endif2967
endif2967:
  %t2980 = load ptr, ptr %v2965
  %t2981 = load ptr, ptr %v2966
  %t2982 = call ptr @__niv_cat(ptr %t2980, ptr %t2981)
  store ptr %t2982, ptr %v2983
  %t2984 = load ptr, ptr %v2965
  %t2985 = call i64 @__niv_ulen(ptr %t2984)
  %t2987 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t2985, i64 1)
  %t2986 = extractvalue { i64, i1 } %t2987, 0
  %t2988 = extractvalue { i64, i1 } %t2987, 1
  br i1 %t2988, label %szbad2989, label %szok2990
szbad2989:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok2990:
  store i64 %t2986, ptr %v2991
  br label %head2992
head2992:
  %t2995 = load ptr, ptr %v2983
  %t2996 = call i64 @__niv_ulen(ptr %t2995)
  %t2997 = icmp sgt i64 %t2996, 1
  store i1 %t2997, ptr %v2998
  br i1 %t2997, label %rhs2999, label %done3000
rhs2999:
  %t3001 = load ptr, ptr %v2983
  %t3002 = call i32 @nv_starts(ptr %t3001, ptr @.s11)
  %t3003 = icmp ne i32 %t3002, 0
  store i1 %t3003, ptr %v2998
  br label %done3000
done3000:
  %t3004 = load i1, ptr %v2998
  br i1 %t3004, label %body2993, label %done2994
body2993:
  %t3005 = load ptr, ptr %v2983
  %t3006 = load ptr, ptr %v2983
  %t3007 = call i64 @__niv_ulen(ptr %t3006)
  %t3008 = call ptr @nv_slice(ptr %t3005, i64 1, i64 %t3007)
  store ptr %t3008, ptr %v2983
  %t3009 = load i64, ptr %v2991
  %t3011 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t3009, i64 1)
  %t3010 = extractvalue { i64, i1 } %t3011, 0
  %t3012 = extractvalue { i64, i1 } %t3011, 1
  br i1 %t3012, label %szbad3013, label %szok3014
szbad3013:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok3014:
  store i64 %t3010, ptr %v2991
  br label %head2992
done2994:
  br label %head3015
head3015:
  %t3018 = load ptr, ptr %v2983
  %t3019 = call i64 @__niv_ulen(ptr %t3018)
  %t3020 = icmp sgt i64 %t3019, 1
  store i1 %t3020, ptr %v3021
  br i1 %t3020, label %rhs3022, label %done3023
rhs3022:
  %t3024 = load ptr, ptr %v2983
  %t3025 = call i32 @nv_ends(ptr %t3024, ptr @.s11)
  %t3026 = icmp ne i32 %t3025, 0
  store i1 %t3026, ptr %v3021
  br label %done3023
done3023:
  %t3027 = load i1, ptr %v3021
  br i1 %t3027, label %body3016, label %done3017
body3016:
  %t3028 = load ptr, ptr %v2983
  %t3029 = load ptr, ptr %v2983
  %t3030 = call i64 @__niv_ulen(ptr %t3029)
  %t3032 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t3030, i64 1)
  %t3031 = extractvalue { i64, i1 } %t3032, 0
  %t3033 = extractvalue { i64, i1 } %t3032, 1
  br i1 %t3033, label %szbad3034, label %szok3035
szbad3034:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok3035:
  %t3036 = call ptr @nv_slice(ptr %t3028, i64 0, i64 %t3031)
  store ptr %t3036, ptr %v2983
  br label %head3015
done3017:
  %t3038 = load ptr, ptr %v2983
  %t3040 = call i32 @strcmp(ptr %t3038, ptr @.s11)
  %t3039 = icmp eq i32 %t3040, 0
  br i1 %t3039, label %then3041, label %else3042
then3041:
  store i64 0, ptr %v2991
  br label %endif3037
else3042:
  br label %endif3037
endif3037:
  %t3043 = load ptr, ptr %v2983
  %t3044 = call ptr @nv_slice(ptr %t3043, i64 0, i64 1)
  store ptr %t3044, ptr %v3045
  %t3047 = load ptr, ptr %v2983
  %t3048 = call i64 @__niv_ulen(ptr %t3047)
  %t3049 = icmp sgt i64 %t3048, 1
  br i1 %t3049, label %then3050, label %else3051
then3050:
  %t3052 = load ptr, ptr %v3045
  %t3053 = call ptr @__niv_cat(ptr %t3052, ptr @.s179)
  %t3054 = load ptr, ptr %v2983
  %t3055 = load ptr, ptr %v2983
  %t3056 = call i64 @__niv_ulen(ptr %t3055)
  %t3057 = call ptr @nv_slice(ptr %t3054, i64 1, i64 %t3056)
  %t3058 = call ptr @__niv_cat(ptr %t3053, ptr %t3057)
  store ptr %t3058, ptr %v3045
  br label %endif3046
else3051:
  br label %endif3046
endif3046:
  store ptr @.s181, ptr %v3059
  %t3061 = load i1, ptr %v2940
  br i1 %t3061, label %then3062, label %else3063
then3062:
  store ptr @.s182, ptr %v3059
  br label %endif3060
else3063:
  br label %endif3060
endif3060:
  %t3064 = load ptr, ptr %v2943
  %t3065 = load ptr, ptr %v3045
  %t3066 = call ptr @__niv_cat(ptr %t3064, ptr %t3065)
  %t3067 = load ptr, ptr %v3059
  %t3068 = call ptr @__niv_cat(ptr %t3066, ptr %t3067)
  %t3069 = load i64, ptr %v2991
  %t3070 = call ptr @__niv_int_str(i64 %t3069)
  %t3071 = call ptr @__niv_cat(ptr %t3068, ptr %t3070)
  ret ptr %t3071
}
define { i8, i64 } @"nv.p_int"(ptr %a0) {
entry:
  %v3072 = alloca ptr
  %v3075 = alloca ptr
  %v3077 = alloca { i8, i64, ptr }
  %v3079 = alloca { i8, i64, ptr }
  store ptr %a0, ptr %v3072
  br label %start
start:
  %t3073 = load ptr, ptr %v3072
  %t3074 = call ptr @nv_trim_x(ptr %t3073, i32 1, i32 1)
  store ptr %t3074, ptr %v3075
  %t3076 = load ptr, ptr %v3075
  call void @nv_parse_int(ptr %v3077, ptr %t3076)
  %t3078 = load { i8, i64, ptr }, ptr %v3077
  store { i8, i64, ptr } %t3078, ptr %v3079
  %t3081 = load { i8, i64, ptr }, ptr %v3079
  %t3082 = extractvalue { i8, i64, ptr } %t3081, 0
  %t3083 = icmp ne i8 %t3082, 0
  br i1 %t3083, label %then3084, label %else3085
then3084:
  %t3086 = load { i8, i64, ptr }, ptr %v3079
  %t3087 = extractvalue { i8, i64, ptr } %t3086, 0
  %t3088 = icmp ne i8 %t3087, 0
  br i1 %t3088, label %unwok3089, label %unwbad3090
unwbad3090:
  %t3091 = extractvalue { i8, i64, ptr } %t3086, 2
  %t3092 = call ptr @__niv_cat(ptr @.s61, ptr %t3091)
  call void @__niv_crash(ptr %t3092)
  unreachable
unwok3089:
  %t3093 = extractvalue { i8, i64, ptr } %t3086, 1
  %t3094 = insertvalue { i8, i64 } undef, i8 1, 0
  %t3095 = insertvalue { i8, i64 } %t3094, i64 %t3093, 1
  ret { i8, i64 } %t3095
else3085:
  br label %endif3080
endif3080:
  %t3096 = insertvalue { i8, i64 } undef, i8 0, 0
  %t3097 = insertvalue { i8, i64 } %t3096, i64 0, 1
  ret { i8, i64 } %t3097
}
define { i8, i64 } @"nv.p_u"(ptr %a0) {
entry:
  %v3098 = alloca ptr
  %v3101 = alloca ptr
  %v3103 = alloca { i8, i64, ptr }
  %v3105 = alloca { i8, i64, ptr }
  %v3110 = alloca i1
  store ptr %a0, ptr %v3098
  br label %start
start:
  %t3099 = load ptr, ptr %v3098
  %t3100 = call ptr @nv_trim_x(ptr %t3099, i32 1, i32 1)
  store ptr %t3100, ptr %v3101
  %t3102 = load ptr, ptr %v3101
  call void @nv_parse_int(ptr %v3103, ptr %t3102)
  %t3104 = load { i8, i64, ptr }, ptr %v3103
  store { i8, i64, ptr } %t3104, ptr %v3105
  %t3107 = load { i8, i64, ptr }, ptr %v3105
  %t3108 = extractvalue { i8, i64, ptr } %t3107, 0
  %t3109 = icmp ne i8 %t3108, 0
  store i1 %t3109, ptr %v3110
  br i1 %t3109, label %rhs3111, label %done3112
rhs3111:
  %t3113 = load { i8, i64, ptr }, ptr %v3105
  %t3114 = extractvalue { i8, i64, ptr } %t3113, 0
  %t3115 = icmp ne i8 %t3114, 0
  br i1 %t3115, label %unwok3116, label %unwbad3117
unwbad3117:
  %t3118 = extractvalue { i8, i64, ptr } %t3113, 2
  %t3119 = call ptr @__niv_cat(ptr @.s61, ptr %t3118)
  call void @__niv_crash(ptr %t3119)
  unreachable
unwok3116:
  %t3120 = extractvalue { i8, i64, ptr } %t3113, 1
  %t3121 = icmp sge i64 %t3120, 0
  store i1 %t3121, ptr %v3110
  br label %done3112
done3112:
  %t3122 = load i1, ptr %v3110
  br i1 %t3122, label %then3123, label %else3124
then3123:
  %t3125 = load { i8, i64, ptr }, ptr %v3105
  %t3126 = extractvalue { i8, i64, ptr } %t3125, 0
  %t3127 = icmp ne i8 %t3126, 0
  br i1 %t3127, label %unwok3128, label %unwbad3129
unwbad3129:
  %t3130 = extractvalue { i8, i64, ptr } %t3125, 2
  %t3131 = call ptr @__niv_cat(ptr @.s61, ptr %t3130)
  call void @__niv_crash(ptr %t3131)
  unreachable
unwok3128:
  %t3132 = extractvalue { i8, i64, ptr } %t3125, 1
  %t3133 = insertvalue { i8, i64 } undef, i8 1, 0
  %t3134 = insertvalue { i8, i64 } %t3133, i64 %t3132, 1
  ret { i8, i64 } %t3134
else3124:
  br label %endif3106
endif3106:
  %t3135 = insertvalue { i8, i64 } undef, i8 0, 0
  %t3136 = insertvalue { i8, i64 } %t3135, i64 0, 1
  ret { i8, i64 } %t3136
}
define { i8, double } @"nv.p_float"(ptr %a0) {
entry:
  %v3137 = alloca ptr
  %v3140 = alloca ptr
  %v3142 = alloca { i8, double, ptr }
  %v3144 = alloca { i8, double, ptr }
  store ptr %a0, ptr %v3137
  br label %start
start:
  %t3138 = load ptr, ptr %v3137
  %t3139 = call ptr @nv_trim_x(ptr %t3138, i32 1, i32 1)
  store ptr %t3139, ptr %v3140
  %t3141 = load ptr, ptr %v3140
  call void @nv_parse_float(ptr %v3142, ptr %t3141)
  %t3143 = load { i8, double, ptr }, ptr %v3142
  store { i8, double, ptr } %t3143, ptr %v3144
  %t3146 = load { i8, double, ptr }, ptr %v3144
  %t3147 = extractvalue { i8, double, ptr } %t3146, 0
  %t3148 = icmp ne i8 %t3147, 0
  br i1 %t3148, label %then3149, label %else3150
then3149:
  %t3151 = load { i8, double, ptr }, ptr %v3144
  %t3152 = extractvalue { i8, double, ptr } %t3151, 0
  %t3153 = icmp ne i8 %t3152, 0
  br i1 %t3153, label %unwok3154, label %unwbad3155
unwbad3155:
  %t3156 = extractvalue { i8, double, ptr } %t3151, 2
  %t3157 = call ptr @__niv_cat(ptr @.s61, ptr %t3156)
  call void @__niv_crash(ptr %t3157)
  unreachable
unwok3154:
  %t3158 = extractvalue { i8, double, ptr } %t3151, 1
  %t3159 = insertvalue { i8, double } undef, i8 1, 0
  %t3160 = insertvalue { i8, double } %t3159, double %t3158, 1
  ret { i8, double } %t3160
else3150:
  br label %endif3145
endif3145:
  %t3161 = insertvalue { i8, double } undef, i8 0, 0
  %t3162 = insertvalue { i8, double } %t3161, double 0.0, 1
  ret { i8, double } %t3162
}
define { i8, i32 } @"nv.p_char"(ptr %a0) {
entry:
  %v3163 = alloca ptr
  store ptr %a0, ptr %v3163
  br label %start
start:
  %t3164 = load ptr, ptr %v3163
  %t3165 = call { i8, i32 } @"nv.t_one_char"(ptr %t3164)
  ret { i8, i32 } %t3165
}
define { i8, i1 } @"nv.p_bool"(ptr %a0) {
entry:
  %v3166 = alloca ptr
  store ptr %a0, ptr %v3166
  br label %start
start:
  %t3167 = load ptr, ptr %v3166
  %t3168 = call { i8, i1 } @"nv.t_yes_no"(ptr %t3167)
  ret { i8, i1 } %t3168
}
define i1 @"nv.t_mark"(i64 %a0) {
entry:
  %v3169 = alloca i64
  %v3172 = alloca i64
  %v3176 = alloca i1
  %v3191 = alloca i1
  %v3200 = alloca i1
  %v3206 = alloca i1
  %v3216 = alloca i1
  %v3225 = alloca i1
  %v3236 = alloca i1
  %v3247 = alloca i1
  %v3258 = alloca i1
  %v3269 = alloca i1
  %v3280 = alloca i1
  %v3291 = alloca i1
  %v3302 = alloca i1
  %v3318 = alloca i1
  %v3329 = alloca i1
  %v3340 = alloca i1
  %v3351 = alloca i1
  %v3362 = alloca i1
  %v3373 = alloca i1
  %v3384 = alloca i1
  %v3394 = alloca i1
  store i64 %a0, ptr %v3169
  br label %start
start:
  %t3170 = load i64, ptr %v3169
  %t3171 = and i64 %t3170, 127
  store i64 %t3171, ptr %v3172
  %t3174 = load i64, ptr %v3169
  %t3175 = icmp sge i64 %t3174, 2304
  store i1 %t3175, ptr %v3176
  br i1 %t3175, label %rhs3177, label %done3178
rhs3177:
  %t3179 = load i64, ptr %v3169
  %t3180 = icmp sle i64 %t3179, 3583
  store i1 %t3180, ptr %v3176
  br label %done3178
done3178:
  %t3181 = load i1, ptr %v3176
  br i1 %t3181, label %then3182, label %else3183
then3182:
  %t3185 = load i64, ptr %v3172
  %t3186 = icmp sle i64 %t3185, 3
  br i1 %t3186, label %then3187, label %else3188
then3187:
  %t3189 = load i64, ptr %v3169
  %t3190 = icmp ne i64 %t3189, 2362
  store i1 %t3190, ptr %v3191
  br i1 %t3190, label %rhs3192, label %done3193
rhs3192:
  %t3194 = load i64, ptr %v3169
  %t3195 = icmp ne i64 %t3194, 2363
  store i1 %t3195, ptr %v3191
  br label %done3193
done3193:
  %t3196 = load i1, ptr %v3191
  ret i1 %t3196
else3188:
  br label %endif3184
endif3184:
  %t3198 = load i64, ptr %v3172
  %t3199 = icmp sge i64 %t3198, 58
  store i1 %t3199, ptr %v3200
  br i1 %t3199, label %rhs3201, label %done3202
rhs3201:
  %t3203 = load i64, ptr %v3172
  %t3204 = icmp sle i64 %t3203, 79
  store i1 %t3204, ptr %v3200
  br label %done3202
done3202:
  %t3205 = load i1, ptr %v3200
  store i1 %t3205, ptr %v3206
  br i1 %t3205, label %rhs3207, label %done3208
rhs3207:
  %t3209 = load i64, ptr %v3172
  %t3210 = icmp ne i64 %t3209, 61
  store i1 %t3210, ptr %v3206
  br label %done3208
done3208:
  %t3211 = load i1, ptr %v3206
  br i1 %t3211, label %then3212, label %else3213
then3212:
  %t3214 = load i64, ptr %v3169
  %t3215 = icmp ne i64 %t3214, 2362
  store i1 %t3215, ptr %v3216
  br i1 %t3215, label %rhs3217, label %done3218
rhs3217:
  %t3219 = load i64, ptr %v3169
  %t3220 = icmp ne i64 %t3219, 2363
  store i1 %t3220, ptr %v3216
  br label %done3218
done3218:
  %t3221 = load i1, ptr %v3216
  ret i1 %t3221
else3213:
  br label %endif3197
endif3197:
  %t3223 = load i64, ptr %v3172
  %t3224 = icmp sge i64 %t3223, 81
  store i1 %t3224, ptr %v3225
  br i1 %t3224, label %rhs3226, label %done3227
rhs3226:
  %t3228 = load i64, ptr %v3172
  %t3229 = icmp sle i64 %t3228, 87
  store i1 %t3229, ptr %v3225
  br label %done3227
done3227:
  %t3230 = load i1, ptr %v3225
  br i1 %t3230, label %then3231, label %else3232
then3231:
  ret i1 true
else3232:
  br label %endif3222
endif3222:
  %t3234 = load i64, ptr %v3172
  %t3235 = icmp eq i64 %t3234, 98
  store i1 %t3235, ptr %v3236
  br i1 %t3235, label %done3238, label %rhs3237
rhs3237:
  %t3239 = load i64, ptr %v3172
  %t3240 = icmp eq i64 %t3239, 99
  store i1 %t3240, ptr %v3236
  br label %done3238
done3238:
  %t3241 = load i1, ptr %v3236
  br i1 %t3241, label %then3242, label %else3243
then3242:
  ret i1 true
else3243:
  br label %endif3233
endif3233:
  br label %endif3173
else3183:
  br label %endif3173
endif3173:
  %t3245 = load i64, ptr %v3169
  %t3246 = icmp sge i64 %t3245, 1425
  store i1 %t3246, ptr %v3247
  br i1 %t3246, label %rhs3248, label %done3249
rhs3248:
  %t3250 = load i64, ptr %v3169
  %t3251 = icmp sle i64 %t3250, 1469
  store i1 %t3251, ptr %v3247
  br label %done3249
done3249:
  %t3252 = load i1, ptr %v3247
  br i1 %t3252, label %then3253, label %else3254
then3253:
  ret i1 true
else3254:
  br label %endif3244
endif3244:
  %t3256 = load i64, ptr %v3169
  %t3257 = icmp sge i64 %t3256, 1471
  store i1 %t3257, ptr %v3258
  br i1 %t3257, label %rhs3259, label %done3260
rhs3259:
  %t3261 = load i64, ptr %v3169
  %t3262 = icmp sle i64 %t3261, 1479
  store i1 %t3262, ptr %v3258
  br label %done3260
done3260:
  %t3263 = load i1, ptr %v3258
  br i1 %t3263, label %then3264, label %else3265
then3264:
  ret i1 true
else3265:
  br label %endif3255
endif3255:
  %t3267 = load i64, ptr %v3169
  %t3268 = icmp sge i64 %t3267, 1611
  store i1 %t3268, ptr %v3269
  br i1 %t3268, label %rhs3270, label %done3271
rhs3270:
  %t3272 = load i64, ptr %v3169
  %t3273 = icmp sle i64 %t3272, 1631
  store i1 %t3273, ptr %v3269
  br label %done3271
done3271:
  %t3274 = load i1, ptr %v3269
  br i1 %t3274, label %then3275, label %else3276
then3275:
  ret i1 true
else3276:
  br label %endif3266
endif3266:
  %t3278 = load i64, ptr %v3169
  %t3279 = icmp eq i64 %t3278, 1648
  store i1 %t3279, ptr %v3280
  br i1 %t3279, label %done3282, label %rhs3281
rhs3281:
  %t3283 = load i64, ptr %v3169
  %t3284 = icmp eq i64 %t3283, 3633
  store i1 %t3284, ptr %v3280
  br label %done3282
done3282:
  %t3285 = load i1, ptr %v3280
  br i1 %t3285, label %then3286, label %else3287
then3286:
  ret i1 true
else3287:
  br label %endif3277
endif3277:
  %t3289 = load i64, ptr %v3169
  %t3290 = icmp sge i64 %t3289, 3636
  store i1 %t3290, ptr %v3291
  br i1 %t3290, label %rhs3292, label %done3293
rhs3292:
  %t3294 = load i64, ptr %v3169
  %t3295 = icmp sle i64 %t3294, 3642
  store i1 %t3295, ptr %v3291
  br label %done3293
done3293:
  %t3296 = load i1, ptr %v3291
  br i1 %t3296, label %then3297, label %else3298
then3297:
  ret i1 true
else3298:
  br label %endif3288
endif3288:
  %t3300 = load i64, ptr %v3169
  %t3301 = icmp sge i64 %t3300, 3655
  store i1 %t3301, ptr %v3302
  br i1 %t3301, label %rhs3303, label %done3304
rhs3303:
  %t3305 = load i64, ptr %v3169
  %t3306 = icmp sle i64 %t3305, 3662
  store i1 %t3306, ptr %v3302
  br label %done3304
done3304:
  %t3307 = load i1, ptr %v3302
  br i1 %t3307, label %then3308, label %else3309
then3308:
  ret i1 true
else3309:
  br label %endif3299
endif3299:
  %t3311 = load i64, ptr %v3169
  %t3312 = icmp eq i64 %t3311, 3761
  br i1 %t3312, label %then3313, label %else3314
then3313:
  ret i1 true
else3314:
  br label %endif3310
endif3310:
  %t3316 = load i64, ptr %v3169
  %t3317 = icmp sge i64 %t3316, 3764
  store i1 %t3317, ptr %v3318
  br i1 %t3317, label %rhs3319, label %done3320
rhs3319:
  %t3321 = load i64, ptr %v3169
  %t3322 = icmp sle i64 %t3321, 3772
  store i1 %t3322, ptr %v3318
  br label %done3320
done3320:
  %t3323 = load i1, ptr %v3318
  br i1 %t3323, label %then3324, label %else3325
then3324:
  ret i1 true
else3325:
  br label %endif3315
endif3315:
  %t3327 = load i64, ptr %v3169
  %t3328 = icmp sge i64 %t3327, 3784
  store i1 %t3328, ptr %v3329
  br i1 %t3328, label %rhs3330, label %done3331
rhs3330:
  %t3332 = load i64, ptr %v3169
  %t3333 = icmp sle i64 %t3332, 3789
  store i1 %t3333, ptr %v3329
  br label %done3331
done3331:
  %t3334 = load i1, ptr %v3329
  br i1 %t3334, label %then3335, label %else3336
then3335:
  ret i1 true
else3336:
  br label %endif3326
endif3326:
  %t3338 = load i64, ptr %v3169
  %t3339 = icmp sge i64 %t3338, 6832
  store i1 %t3339, ptr %v3340
  br i1 %t3339, label %rhs3341, label %done3342
rhs3341:
  %t3343 = load i64, ptr %v3169
  %t3344 = icmp sle i64 %t3343, 6911
  store i1 %t3344, ptr %v3340
  br label %done3342
done3342:
  %t3345 = load i1, ptr %v3340
  br i1 %t3345, label %then3346, label %else3347
then3346:
  ret i1 true
else3347:
  br label %endif3337
endif3337:
  %t3349 = load i64, ptr %v3169
  %t3350 = icmp sge i64 %t3349, 8400
  store i1 %t3350, ptr %v3351
  br i1 %t3350, label %rhs3352, label %done3353
rhs3352:
  %t3354 = load i64, ptr %v3169
  %t3355 = icmp sle i64 %t3354, 8447
  store i1 %t3355, ptr %v3351
  br label %done3353
done3353:
  %t3356 = load i1, ptr %v3351
  br i1 %t3356, label %then3357, label %else3358
then3357:
  ret i1 true
else3358:
  br label %endif3348
endif3348:
  %t3360 = load i64, ptr %v3169
  %t3361 = icmp sge i64 %t3360, 768
  store i1 %t3361, ptr %v3362
  br i1 %t3361, label %rhs3363, label %done3364
rhs3363:
  %t3365 = load i64, ptr %v3169
  %t3366 = icmp sle i64 %t3365, 879
  store i1 %t3366, ptr %v3362
  br label %done3364
done3364:
  %t3367 = load i1, ptr %v3362
  br i1 %t3367, label %then3368, label %else3369
then3368:
  ret i1 true
else3369:
  br label %endif3359
endif3359:
  %t3371 = load i64, ptr %v3169
  %t3372 = icmp eq i64 %t3371, 8205
  store i1 %t3372, ptr %v3373
  br i1 %t3372, label %done3375, label %rhs3374
rhs3374:
  %t3376 = load i64, ptr %v3169
  %t3377 = icmp eq i64 %t3376, 8204
  store i1 %t3377, ptr %v3373
  br label %done3375
done3375:
  %t3378 = load i1, ptr %v3373
  br i1 %t3378, label %then3379, label %else3380
then3379:
  ret i1 true
else3380:
  br label %endif3370
endif3370:
  %t3382 = load i64, ptr %v3169
  %t3383 = icmp sge i64 %t3382, 65024
  store i1 %t3383, ptr %v3384
  br i1 %t3383, label %rhs3385, label %done3386
rhs3385:
  %t3387 = load i64, ptr %v3169
  %t3388 = icmp sle i64 %t3387, 65039
  store i1 %t3388, ptr %v3384
  br label %done3386
done3386:
  %t3389 = load i1, ptr %v3384
  br i1 %t3389, label %then3390, label %else3391
then3390:
  ret i1 true
else3391:
  br label %endif3381
endif3381:
  %t3392 = load i64, ptr %v3169
  %t3393 = icmp sge i64 %t3392, 127995
  store i1 %t3393, ptr %v3394
  br i1 %t3393, label %rhs3395, label %done3396
rhs3395:
  %t3397 = load i64, ptr %v3169
  %t3398 = icmp sle i64 %t3397, 127999
  store i1 %t3398, ptr %v3394
  br label %done3396
done3396:
  %t3399 = load i1, ptr %v3394
  ret i1 %t3399
}
define %List @"nv.letter_list"(ptr %a0) {
entry:
  %v3400 = alloca ptr
  %v3401 = alloca %List
  %v3402 = alloca i1
  %v3404 = alloca %List
  %v3408 = alloca i64
  %v3417 = alloca i32
  %v3420 = alloca i64
  %v3424 = alloca i1
  %v3429 = alloca i1
  %v3445 = alloca i64
  %v3467 = alloca i1
  %v3472 = alloca i1
  %v3484 = alloca ptr
  %v3487 = alloca i1
  %v3493 = alloca i1
  %v3500 = alloca i1
  %v3506 = alloca i1
  store ptr %a0, ptr %v3400
  br label %start
start:
  store %List zeroinitializer, ptr %v3401
  store i1 false, ptr %v3402
  %t3403 = load ptr, ptr %v3400
  call void @nv_chars(ptr %v3404, ptr %t3403)
  %t3405 = load %List, ptr %v3404
  %t3406 = extractvalue %List %t3405, 0
  %t3407 = extractvalue %List %t3405, 2
  store i64 0, ptr %v3408
  br label %fhead3409
fhead3409:
  %t3413 = load i64, ptr %v3408
  %t3414 = icmp slt i64 %t3413, %t3406
  br i1 %t3414, label %fbody3410, label %fdone3412
fbody3410:
  %t3415 = getelementptr i32, ptr %t3407, i64 %t3413
  %t3416 = load i32, ptr %t3415
  store i32 %t3416, ptr %v3417
  %t3418 = load i32, ptr %v3417
  %t3419 = zext i32 %t3418 to i64
  store i64 %t3419, ptr %v3420
  %t3422 = load i64, ptr %v3420
  %t3423 = call i1 @"nv.t_mark"(i64 %t3422)
  store i1 %t3423, ptr %v3424
  br i1 %t3423, label %done3426, label %rhs3425
rhs3425:
  %t3427 = load i1, ptr %v3402
  store i1 %t3427, ptr %v3424
  br label %done3426
done3426:
  %t3428 = load i1, ptr %v3424
  store i1 %t3428, ptr %v3429
  br i1 %t3428, label %rhs3430, label %done3431
rhs3430:
  %t3432 = load %List, ptr %v3401
  %t3433 = extractvalue %List %t3432, 0
  %t3434 = icmp sgt i64 %t3433, 0
  store i1 %t3434, ptr %v3429
  br label %done3431
done3431:
  %t3435 = load i1, ptr %v3429
  br i1 %t3435, label %then3436, label %else3437
then3436:
  %t3438 = load %List, ptr %v3401
  %t3439 = extractvalue %List %t3438, 0
  %t3441 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t3439, i64 1)
  %t3440 = extractvalue { i64, i1 } %t3441, 0
  %t3442 = extractvalue { i64, i1 } %t3441, 1
  br i1 %t3442, label %szbad3443, label %szok3444
szbad3443:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok3444:
  store i64 %t3440, ptr %v3445
  %t3446 = load i64, ptr %v3445
  %t3447 = getelementptr %List, ptr %v3401, i32 0, i32 0
  %t3448 = load i64, ptr %t3447
  %t3449 = call i64 @__niv_idx(i64 %t3448, i64 %t3446, ptr @.s183)
  %t3450 = getelementptr %List, ptr %v3401, i32 0, i32 2
  %t3451 = load ptr, ptr %t3450
  %t3452 = getelementptr ptr, ptr %t3451, i64 %t3449
  %t3453 = load i64, ptr %v3445
  %t3454 = getelementptr %List, ptr %v3401, i32 0, i32 0
  %t3455 = load i64, ptr %t3454
  %t3456 = call i64 @__niv_idx(i64 %t3455, i64 %t3453, ptr @.s183)
  %t3457 = getelementptr %List, ptr %v3401, i32 0, i32 2
  %t3458 = load ptr, ptr %t3457
  %t3459 = getelementptr ptr, ptr %t3458, i64 %t3456
  %t3460 = load ptr, ptr %t3459
  %t3461 = load i32, ptr %v3417
  %t3462 = call ptr @nv_chr_str(i32 %t3461)
  %t3463 = call ptr @__niv_cat(ptr %t3460, ptr %t3462)
  store ptr %t3463, ptr %t3452
  br label %endif3421
else3437:
  br label %endif3421
endif3421:
  %t3465 = load i64, ptr %v3420
  %t3466 = call i1 @"nv.t_mark"(i64 %t3465)
  store i1 %t3466, ptr %v3467
  br i1 %t3466, label %done3469, label %rhs3468
rhs3468:
  %t3470 = load i1, ptr %v3402
  store i1 %t3470, ptr %v3467
  br label %done3469
done3469:
  %t3471 = load i1, ptr %v3467
  store i1 %t3471, ptr %v3472
  br i1 %t3471, label %rhs3473, label %done3474
rhs3473:
  %t3475 = load %List, ptr %v3401
  %t3476 = extractvalue %List %t3475, 0
  %t3477 = icmp sgt i64 %t3476, 0
  store i1 %t3477, ptr %v3472
  br label %done3474
done3474:
  %t3478 = load i1, ptr %v3472
  %t3479 = xor i1 %t3478, true
  br i1 %t3479, label %then3480, label %else3481
then3480:
  %t3482 = load i32, ptr %v3417
  %t3483 = call ptr @nv_chr_str(i32 %t3482)
  store ptr %t3483, ptr %v3484
  call void @__niv_push(ptr %v3401, ptr %v3484, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif3464
else3481:
  br label %endif3464
endif3464:
  %t3485 = load i64, ptr %v3420
  %t3486 = icmp sge i64 %t3485, 2304
  store i1 %t3486, ptr %v3487
  br i1 %t3486, label %rhs3488, label %done3489
rhs3488:
  %t3490 = load i64, ptr %v3420
  %t3491 = icmp sle i64 %t3490, 3583
  store i1 %t3491, ptr %v3487
  br label %done3489
done3489:
  %t3492 = load i1, ptr %v3487
  store i1 %t3492, ptr %v3493
  br i1 %t3492, label %rhs3494, label %done3495
rhs3494:
  %t3496 = load i64, ptr %v3420
  %t3497 = and i64 %t3496, 127
  %t3498 = icmp eq i64 %t3497, 77
  store i1 %t3498, ptr %v3493
  br label %done3495
done3495:
  %t3499 = load i1, ptr %v3493
  store i1 %t3499, ptr %v3500
  br i1 %t3499, label %done3502, label %rhs3501
rhs3501:
  %t3503 = load i64, ptr %v3420
  %t3504 = icmp eq i64 %t3503, 3530
  store i1 %t3504, ptr %v3500
  br label %done3502
done3502:
  %t3505 = load i1, ptr %v3500
  store i1 %t3505, ptr %v3506
  br i1 %t3505, label %done3508, label %rhs3507
rhs3507:
  %t3509 = load i64, ptr %v3420
  %t3510 = icmp eq i64 %t3509, 8205
  store i1 %t3510, ptr %v3506
  br label %done3508
done3508:
  %t3511 = load i1, ptr %v3506
  store i1 %t3511, ptr %v3402
  br label %fstep3411
fstep3411:
  %t3512 = load i64, ptr %v3408
  %t3513 = add i64 %t3512, 1
  store i64 %t3513, ptr %v3408
  br label %fhead3409
fdone3412:
  %t3514 = load %List, ptr %v3401
  %t3515 = call %List @"clone.List_of_String"(%List %t3514)
  ret %List %t3515
}
define i64 @"nv.letters"(ptr %a0) {
entry:
  %v3516 = alloca ptr
  store ptr %a0, ptr %v3516
  br label %start
start:
  %t3517 = load ptr, ptr %v3516
  %t3518 = call %List @"nv.letter_list"(ptr %t3517)
  %t3519 = extractvalue %List %t3518, 0
  ret i64 %t3519
}
define i1 @"nv.char_is_digit"(i32 %a0) {
entry:
  %v3520 = alloca i32
  %v3523 = alloca i64
  %v3526 = alloca i1
  store i32 %a0, ptr %v3520
  br label %start
start:
  %t3521 = load i32, ptr %v3520
  %t3522 = zext i32 %t3521 to i64
  store i64 %t3522, ptr %v3523
  %t3524 = load i64, ptr %v3523
  %t3525 = icmp sge i64 %t3524, 48
  store i1 %t3525, ptr %v3526
  br i1 %t3525, label %rhs3527, label %done3528
rhs3527:
  %t3529 = load i64, ptr %v3523
  %t3530 = icmp sle i64 %t3529, 57
  store i1 %t3530, ptr %v3526
  br label %done3528
done3528:
  %t3531 = load i1, ptr %v3526
  ret i1 %t3531
}
define i1 @"nv.char_is_space"(i32 %a0) {
entry:
  %v3532 = alloca i32
  %v3535 = alloca i64
  %v3539 = alloca i1
  %v3550 = alloca i1
  %v3556 = alloca i1
  %v3562 = alloca i1
  %v3568 = alloca i1
  %v3574 = alloca i1
  %v3580 = alloca i1
  %v3586 = alloca i1
  %v3592 = alloca i1
  %v3602 = alloca i1
  store i32 %a0, ptr %v3532
  br label %start
start:
  %t3533 = load i32, ptr %v3532
  %t3534 = zext i32 %t3533 to i64
  store i64 %t3534, ptr %v3535
  %t3537 = load i64, ptr %v3535
  %t3538 = icmp sge i64 %t3537, 9
  store i1 %t3538, ptr %v3539
  br i1 %t3538, label %rhs3540, label %done3541
rhs3540:
  %t3542 = load i64, ptr %v3535
  %t3543 = icmp sle i64 %t3542, 13
  store i1 %t3543, ptr %v3539
  br label %done3541
done3541:
  %t3544 = load i1, ptr %v3539
  br i1 %t3544, label %then3545, label %else3546
then3545:
  ret i1 true
else3546:
  br label %endif3536
endif3536:
  %t3548 = load i64, ptr %v3535
  %t3549 = icmp eq i64 %t3548, 32
  store i1 %t3549, ptr %v3550
  br i1 %t3549, label %done3552, label %rhs3551
rhs3551:
  %t3553 = load i64, ptr %v3535
  %t3554 = icmp eq i64 %t3553, 133
  store i1 %t3554, ptr %v3550
  br label %done3552
done3552:
  %t3555 = load i1, ptr %v3550
  store i1 %t3555, ptr %v3556
  br i1 %t3555, label %done3558, label %rhs3557
rhs3557:
  %t3559 = load i64, ptr %v3535
  %t3560 = icmp eq i64 %t3559, 160
  store i1 %t3560, ptr %v3556
  br label %done3558
done3558:
  %t3561 = load i1, ptr %v3556
  store i1 %t3561, ptr %v3562
  br i1 %t3561, label %done3564, label %rhs3563
rhs3563:
  %t3565 = load i64, ptr %v3535
  %t3566 = icmp eq i64 %t3565, 5760
  store i1 %t3566, ptr %v3562
  br label %done3564
done3564:
  %t3567 = load i1, ptr %v3562
  store i1 %t3567, ptr %v3568
  br i1 %t3567, label %done3570, label %rhs3569
rhs3569:
  %t3571 = load i64, ptr %v3535
  %t3572 = icmp eq i64 %t3571, 8232
  store i1 %t3572, ptr %v3568
  br label %done3570
done3570:
  %t3573 = load i1, ptr %v3568
  store i1 %t3573, ptr %v3574
  br i1 %t3573, label %done3576, label %rhs3575
rhs3575:
  %t3577 = load i64, ptr %v3535
  %t3578 = icmp eq i64 %t3577, 8233
  store i1 %t3578, ptr %v3574
  br label %done3576
done3576:
  %t3579 = load i1, ptr %v3574
  store i1 %t3579, ptr %v3580
  br i1 %t3579, label %done3582, label %rhs3581
rhs3581:
  %t3583 = load i64, ptr %v3535
  %t3584 = icmp eq i64 %t3583, 8239
  store i1 %t3584, ptr %v3580
  br label %done3582
done3582:
  %t3585 = load i1, ptr %v3580
  store i1 %t3585, ptr %v3586
  br i1 %t3585, label %done3588, label %rhs3587
rhs3587:
  %t3589 = load i64, ptr %v3535
  %t3590 = icmp eq i64 %t3589, 8287
  store i1 %t3590, ptr %v3586
  br label %done3588
done3588:
  %t3591 = load i1, ptr %v3586
  store i1 %t3591, ptr %v3592
  br i1 %t3591, label %done3594, label %rhs3593
rhs3593:
  %t3595 = load i64, ptr %v3535
  %t3596 = icmp eq i64 %t3595, 12288
  store i1 %t3596, ptr %v3592
  br label %done3594
done3594:
  %t3597 = load i1, ptr %v3592
  br i1 %t3597, label %then3598, label %else3599
then3598:
  ret i1 true
else3599:
  br label %endif3547
endif3547:
  %t3600 = load i64, ptr %v3535
  %t3601 = icmp sge i64 %t3600, 8192
  store i1 %t3601, ptr %v3602
  br i1 %t3601, label %rhs3603, label %done3604
rhs3603:
  %t3605 = load i64, ptr %v3535
  %t3606 = icmp sle i64 %t3605, 8202
  store i1 %t3606, ptr %v3602
  br label %done3604
done3604:
  %t3607 = load i1, ptr %v3602
  ret i1 %t3607
}
define i1 @"nv.char_is_upper"(i32 %a0) {
entry:
  %v3608 = alloca i32
  %v3611 = alloca i64
  %v3619 = alloca i1
  %v3630 = alloca i1
  store i32 %a0, ptr %v3608
  br label %start
start:
  %t3609 = load i32, ptr %v3608
  %t3610 = zext i32 %t3609 to i64
  store i64 %t3610, ptr %v3611
  %t3613 = load i64, ptr %v3611
  %t3614 = icmp slt i64 %t3613, 128
  br i1 %t3614, label %then3615, label %else3616
then3615:
  %t3617 = load i64, ptr %v3611
  %t3618 = icmp sge i64 %t3617, 65
  store i1 %t3618, ptr %v3619
  br i1 %t3618, label %rhs3620, label %done3621
rhs3620:
  %t3622 = load i64, ptr %v3611
  %t3623 = icmp sle i64 %t3622, 90
  store i1 %t3623, ptr %v3619
  br label %done3621
done3621:
  %t3624 = load i1, ptr %v3619
  ret i1 %t3624
else3616:
  br label %endif3612
endif3612:
  %t3625 = load i64, ptr %v3611
  %t3626 = trunc i64 %t3625 to i32
  %t3627 = load i32, ptr %v3608
  %t3628 = call i32 @nv_chr_lower(i32 %t3627)
  %t3629 = icmp ne i32 %t3626, %t3628
  store i1 %t3629, ptr %v3630
  br i1 %t3629, label %rhs3631, label %done3632
rhs3631:
  %t3633 = load i64, ptr %v3611
  %t3634 = trunc i64 %t3633 to i32
  %t3635 = load i32, ptr %v3608
  %t3636 = icmp eq i32 %t3634, %t3635
  store i1 %t3636, ptr %v3630
  br label %done3632
done3632:
  %t3637 = load i1, ptr %v3630
  ret i1 %t3637
}
define i1 @"nv.char_is_lower"(i32 %a0) {
entry:
  %v3638 = alloca i32
  %v3641 = alloca i64
  %v3649 = alloca i1
  store i32 %a0, ptr %v3638
  br label %start
start:
  %t3639 = load i32, ptr %v3638
  %t3640 = zext i32 %t3639 to i64
  store i64 %t3640, ptr %v3641
  %t3643 = load i64, ptr %v3641
  %t3644 = icmp slt i64 %t3643, 128
  br i1 %t3644, label %then3645, label %else3646
then3645:
  %t3647 = load i64, ptr %v3641
  %t3648 = icmp sge i64 %t3647, 97
  store i1 %t3648, ptr %v3649
  br i1 %t3648, label %rhs3650, label %done3651
rhs3650:
  %t3652 = load i64, ptr %v3641
  %t3653 = icmp sle i64 %t3652, 122
  store i1 %t3653, ptr %v3649
  br label %done3651
done3651:
  %t3654 = load i1, ptr %v3649
  ret i1 %t3654
else3646:
  br label %endif3642
endif3642:
  %t3655 = load i32, ptr %v3638
  %t3656 = call i32 @nv_chr_upper(i32 %t3655)
  %t3657 = load i32, ptr %v3638
  %t3658 = icmp ne i32 %t3656, %t3657
  ret i1 %t3658
}
define i1 @"nv.char_is_letter"(i32 %a0) {
entry:
  %v3659 = alloca i32
  %v3662 = alloca i64
  %v3670 = alloca i1
  %v3676 = alloca i1
  %v3681 = alloca i1
  %v3691 = alloca i1
  %v3697 = alloca i1
  %v3708 = alloca i1
  %v3718 = alloca i1
  %v3727 = alloca i1
  %v3737 = alloca i1
  %v3743 = alloca i1
  %v3749 = alloca i1
  %v3755 = alloca i1
  %v3760 = alloca i1
  %v3769 = alloca i1
  %v3780 = alloca i1
  %v3791 = alloca i1
  %v3801 = alloca i64
  %v3810 = alloca i1
  %v3823 = alloca i1
  %v3834 = alloca i1
  %v3845 = alloca i1
  %v3856 = alloca i1
  %v3866 = alloca i1
  store i32 %a0, ptr %v3659
  br label %start
start:
  %t3660 = load i32, ptr %v3659
  %t3661 = zext i32 %t3660 to i64
  store i64 %t3661, ptr %v3662
  %t3664 = load i64, ptr %v3662
  %t3665 = icmp slt i64 %t3664, 128
  br i1 %t3665, label %then3666, label %else3667
then3666:
  %t3668 = load i64, ptr %v3662
  %t3669 = icmp sge i64 %t3668, 65
  store i1 %t3669, ptr %v3670
  br i1 %t3669, label %rhs3671, label %done3672
rhs3671:
  %t3673 = load i64, ptr %v3662
  %t3674 = icmp sle i64 %t3673, 90
  store i1 %t3674, ptr %v3670
  br label %done3672
done3672:
  %t3675 = load i1, ptr %v3670
  store i1 %t3675, ptr %v3676
  br i1 %t3675, label %done3678, label %rhs3677
rhs3677:
  %t3679 = load i64, ptr %v3662
  %t3680 = icmp sge i64 %t3679, 97
  store i1 %t3680, ptr %v3681
  br i1 %t3680, label %rhs3682, label %done3683
rhs3682:
  %t3684 = load i64, ptr %v3662
  %t3685 = icmp sle i64 %t3684, 122
  store i1 %t3685, ptr %v3681
  br label %done3683
done3683:
  %t3686 = load i1, ptr %v3681
  store i1 %t3686, ptr %v3676
  br label %done3678
done3678:
  %t3687 = load i1, ptr %v3676
  ret i1 %t3687
else3667:
  br label %endif3663
endif3663:
  %t3689 = load i64, ptr %v3662
  %t3690 = icmp eq i64 %t3689, 170
  store i1 %t3690, ptr %v3691
  br i1 %t3690, label %done3693, label %rhs3692
rhs3692:
  %t3694 = load i64, ptr %v3662
  %t3695 = icmp eq i64 %t3694, 181
  store i1 %t3695, ptr %v3691
  br label %done3693
done3693:
  %t3696 = load i1, ptr %v3691
  store i1 %t3696, ptr %v3697
  br i1 %t3696, label %done3699, label %rhs3698
rhs3698:
  %t3700 = load i64, ptr %v3662
  %t3701 = icmp eq i64 %t3700, 186
  store i1 %t3701, ptr %v3697
  br label %done3699
done3699:
  %t3702 = load i1, ptr %v3697
  br i1 %t3702, label %then3703, label %else3704
then3703:
  ret i1 true
else3704:
  br label %endif3688
endif3688:
  %t3706 = load i64, ptr %v3662
  %t3707 = icmp sge i64 %t3706, 192
  store i1 %t3707, ptr %v3708
  br i1 %t3707, label %rhs3709, label %done3710
rhs3709:
  %t3711 = load i64, ptr %v3662
  %t3712 = icmp sle i64 %t3711, 591
  store i1 %t3712, ptr %v3708
  br label %done3710
done3710:
  %t3713 = load i1, ptr %v3708
  br i1 %t3713, label %then3714, label %else3715
then3714:
  %t3716 = load i64, ptr %v3662
  %t3717 = icmp ne i64 %t3716, 215
  store i1 %t3717, ptr %v3718
  br i1 %t3717, label %rhs3719, label %done3720
rhs3719:
  %t3721 = load i64, ptr %v3662
  %t3722 = icmp ne i64 %t3721, 247
  store i1 %t3722, ptr %v3718
  br label %done3720
done3720:
  %t3723 = load i1, ptr %v3718
  ret i1 %t3723
else3715:
  br label %endif3705
endif3705:
  %t3725 = load i64, ptr %v3662
  %t3726 = icmp sge i64 %t3725, 880
  store i1 %t3726, ptr %v3727
  br i1 %t3726, label %rhs3728, label %done3729
rhs3728:
  %t3730 = load i64, ptr %v3662
  %t3731 = icmp sle i64 %t3730, 1327
  store i1 %t3731, ptr %v3727
  br label %done3729
done3729:
  %t3732 = load i1, ptr %v3727
  br i1 %t3732, label %then3733, label %else3734
then3733:
  %t3735 = load i64, ptr %v3662
  %t3736 = icmp eq i64 %t3735, 894
  store i1 %t3736, ptr %v3737
  br i1 %t3736, label %done3739, label %rhs3738
rhs3738:
  %t3740 = load i64, ptr %v3662
  %t3741 = icmp eq i64 %t3740, 903
  store i1 %t3741, ptr %v3737
  br label %done3739
done3739:
  %t3742 = load i1, ptr %v3737
  store i1 %t3742, ptr %v3743
  br i1 %t3742, label %done3745, label %rhs3744
rhs3744:
  %t3746 = load i64, ptr %v3662
  %t3747 = icmp eq i64 %t3746, 900
  store i1 %t3747, ptr %v3743
  br label %done3745
done3745:
  %t3748 = load i1, ptr %v3743
  store i1 %t3748, ptr %v3749
  br i1 %t3748, label %done3751, label %rhs3750
rhs3750:
  %t3752 = load i64, ptr %v3662
  %t3753 = icmp eq i64 %t3752, 901
  store i1 %t3753, ptr %v3749
  br label %done3751
done3751:
  %t3754 = load i1, ptr %v3749
  store i1 %t3754, ptr %v3755
  br i1 %t3754, label %done3757, label %rhs3756
rhs3756:
  %t3758 = load i64, ptr %v3662
  %t3759 = icmp eq i64 %t3758, 902
  store i1 %t3759, ptr %v3760
  br i1 %t3759, label %rhs3761, label %done3762
rhs3761:
  store i1 false, ptr %v3760
  br label %done3762
done3762:
  %t3763 = load i1, ptr %v3760
  store i1 %t3763, ptr %v3755
  br label %done3757
done3757:
  %t3764 = load i1, ptr %v3755
  %t3765 = xor i1 %t3764, true
  ret i1 %t3765
else3734:
  br label %endif3724
endif3724:
  %t3767 = load i64, ptr %v3662
  %t3768 = icmp sge i64 %t3767, 1488
  store i1 %t3768, ptr %v3769
  br i1 %t3768, label %rhs3770, label %done3771
rhs3770:
  %t3772 = load i64, ptr %v3662
  %t3773 = icmp sle i64 %t3772, 1514
  store i1 %t3773, ptr %v3769
  br label %done3771
done3771:
  %t3774 = load i1, ptr %v3769
  br i1 %t3774, label %then3775, label %else3776
then3775:
  ret i1 true
else3776:
  br label %endif3766
endif3766:
  %t3778 = load i64, ptr %v3662
  %t3779 = icmp sge i64 %t3778, 1568
  store i1 %t3779, ptr %v3780
  br i1 %t3779, label %rhs3781, label %done3782
rhs3781:
  %t3783 = load i64, ptr %v3662
  %t3784 = icmp sle i64 %t3783, 1610
  store i1 %t3784, ptr %v3780
  br label %done3782
done3782:
  %t3785 = load i1, ptr %v3780
  br i1 %t3785, label %then3786, label %else3787
then3786:
  ret i1 true
else3787:
  br label %endif3777
endif3777:
  %t3789 = load i64, ptr %v3662
  %t3790 = icmp sge i64 %t3789, 2304
  store i1 %t3790, ptr %v3791
  br i1 %t3790, label %rhs3792, label %done3793
rhs3792:
  %t3794 = load i64, ptr %v3662
  %t3795 = icmp sle i64 %t3794, 3583
  store i1 %t3795, ptr %v3791
  br label %done3793
done3793:
  %t3796 = load i1, ptr %v3791
  br i1 %t3796, label %then3797, label %else3798
then3797:
  %t3799 = load i64, ptr %v3662
  %t3800 = and i64 %t3799, 127
  store i64 %t3800, ptr %v3801
  %t3803 = load i64, ptr %v3662
  %t3804 = call i1 @"nv.t_mark"(i64 %t3803)
  br i1 %t3804, label %then3805, label %else3806
then3805:
  ret i1 false
else3806:
  br label %endif3802
endif3802:
  %t3808 = load i64, ptr %v3801
  %t3809 = icmp sge i64 %t3808, 100
  store i1 %t3809, ptr %v3810
  br i1 %t3809, label %rhs3811, label %done3812
rhs3811:
  %t3813 = load i64, ptr %v3801
  %t3814 = icmp sle i64 %t3813, 111
  store i1 %t3814, ptr %v3810
  br label %done3812
done3812:
  %t3815 = load i1, ptr %v3810
  br i1 %t3815, label %then3816, label %else3817
then3816:
  ret i1 false
else3817:
  br label %endif3807
endif3807:
  %t3818 = load i64, ptr %v3801
  %t3819 = icmp sge i64 %t3818, 4
  ret i1 %t3819
else3798:
  br label %endif3788
endif3788:
  %t3821 = load i64, ptr %v3662
  %t3822 = icmp sge i64 %t3821, 3585
  store i1 %t3822, ptr %v3823
  br i1 %t3822, label %rhs3824, label %done3825
rhs3824:
  %t3826 = load i64, ptr %v3662
  %t3827 = icmp sle i64 %t3826, 3630
  store i1 %t3827, ptr %v3823
  br label %done3825
done3825:
  %t3828 = load i1, ptr %v3823
  br i1 %t3828, label %then3829, label %else3830
then3829:
  ret i1 true
else3830:
  br label %endif3820
endif3820:
  %t3832 = load i64, ptr %v3662
  %t3833 = icmp sge i64 %t3832, 12353
  store i1 %t3833, ptr %v3834
  br i1 %t3833, label %rhs3835, label %done3836
rhs3835:
  %t3837 = load i64, ptr %v3662
  %t3838 = icmp sle i64 %t3837, 12438
  store i1 %t3838, ptr %v3834
  br label %done3836
done3836:
  %t3839 = load i1, ptr %v3834
  br i1 %t3839, label %then3840, label %else3841
then3840:
  ret i1 true
else3841:
  br label %endif3831
endif3831:
  %t3843 = load i64, ptr %v3662
  %t3844 = icmp sge i64 %t3843, 12449
  store i1 %t3844, ptr %v3845
  br i1 %t3844, label %rhs3846, label %done3847
rhs3846:
  %t3848 = load i64, ptr %v3662
  %t3849 = icmp sle i64 %t3848, 12538
  store i1 %t3849, ptr %v3845
  br label %done3847
done3847:
  %t3850 = load i1, ptr %v3845
  br i1 %t3850, label %then3851, label %else3852
then3851:
  ret i1 true
else3852:
  br label %endif3842
endif3842:
  %t3854 = load i64, ptr %v3662
  %t3855 = icmp sge i64 %t3854, 19968
  store i1 %t3855, ptr %v3856
  br i1 %t3855, label %rhs3857, label %done3858
rhs3857:
  %t3859 = load i64, ptr %v3662
  %t3860 = icmp sle i64 %t3859, 40959
  store i1 %t3860, ptr %v3856
  br label %done3858
done3858:
  %t3861 = load i1, ptr %v3856
  br i1 %t3861, label %then3862, label %else3863
then3862:
  ret i1 true
else3863:
  br label %endif3853
endif3853:
  %t3864 = load i64, ptr %v3662
  %t3865 = icmp sge i64 %t3864, 44032
  store i1 %t3865, ptr %v3866
  br i1 %t3865, label %rhs3867, label %done3868
rhs3867:
  %t3869 = load i64, ptr %v3662
  %t3870 = icmp sle i64 %t3869, 55203
  store i1 %t3870, ptr %v3866
  br label %done3868
done3868:
  %t3871 = load i1, ptr %v3866
  ret i1 %t3871
}
define ptr @"nv.h_hex"(i64 %a0) {
entry:
  %v3872 = alloca i64
  %v3878 = alloca ptr
  %v3880 = alloca %List
  %v3882 = alloca %List
  %v3883 = alloca %List
  %v3885 = alloca i64
  %v3904 = alloca ptr
  %v3912 = alloca %List
  store i64 %a0, ptr %v3872
  br label %start
start:
  %t3874 = load i64, ptr %v3872
  %t3875 = icmp eq i64 %t3874, 0
  br i1 %t3875, label %then3876, label %else3877
then3876:
  ret ptr @.s11
else3877:
  br label %endif3873
endif3873:
  store ptr @.s184, ptr %v3878
  %t3879 = load ptr, ptr %v3878
  call void @nv_chars(ptr %v3880, ptr %t3879)
  %t3881 = load %List, ptr %v3880
  store %List %t3881, ptr %v3882
  store %List zeroinitializer, ptr %v3883
  %t3884 = load i64, ptr %v3872
  store i64 %t3884, ptr %v3885
  br label %head3886
head3886:
  %t3889 = load i64, ptr %v3885
  %t3890 = icmp sgt i64 %t3889, 0
  br i1 %t3890, label %body3887, label %done3888
body3887:
  %t3891 = load i64, ptr %v3885
  %t3893 = icmp eq i64 16, 0
  br i1 %t3893, label %div03894, label %divok3895
div03894:
  call void @__niv_div0()
  unreachable
divok3895:
  %t3892 = srem i64 %t3891, 16
  %t3896 = getelementptr %List, ptr %v3882, i32 0, i32 0
  %t3897 = load i64, ptr %t3896
  %t3898 = call i64 @__niv_idx(i64 %t3897, i64 %t3892, ptr @.s185)
  %t3899 = getelementptr %List, ptr %v3882, i32 0, i32 2
  %t3900 = load ptr, ptr %t3899
  %t3901 = getelementptr i32, ptr %t3900, i64 %t3898
  %t3902 = load i32, ptr %t3901
  %t3903 = call ptr @nv_chr_str(i32 %t3902)
  store ptr %t3903, ptr %v3904
  call void @__niv_push(ptr %v3883, ptr %v3904, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t3905 = load i64, ptr %v3885
  %t3907 = icmp eq i64 16, 0
  br i1 %t3907, label %div03908, label %divok3909
div03908:
  call void @__niv_div0()
  unreachable
divok3909:
  %t3906 = sdiv i64 %t3905, 16
  store i64 %t3906, ptr %v3885
  br label %head3886
done3888:
  %t3910 = load %List, ptr %v3883
  %t3911 = call %List @"ltool.reversed.List_of_String"(%List %t3910)
  store %List %t3911, ptr %v3912
  %t3913 = load %List, ptr %v3912
  %t3915 = call ptr @"join.String"(%List %t3913, ptr @.s2)
  ret ptr %t3915
}
define ptr @"nv.j_dq"() {
entry:
  br label %start
start:
  %t3916 = trunc i64 34 to i32
  %t3917 = call ptr @nv_chr_str(i32 %t3916)
  ret ptr %t3917
}
define ptr @"nv.j_bs"() {
entry:
  br label %start
start:
  %t3918 = trunc i64 92 to i32
  %t3919 = call ptr @nv_chr_str(i32 %t3918)
  ret ptr %t3919
}
define ptr @"nv.j_lb"() {
entry:
  br label %start
start:
  %t3920 = trunc i64 123 to i32
  %t3921 = call ptr @nv_chr_str(i32 %t3920)
  ret ptr %t3921
}
define ptr @"nv.j_rb"() {
entry:
  br label %start
start:
  %t3922 = trunc i64 125 to i32
  %t3923 = call ptr @nv_chr_str(i32 %t3922)
  ret ptr %t3923
}
define ptr @"nv.json_quote"(ptr %a0) {
entry:
  %v3924 = alloca ptr
  %v3925 = alloca %List
  %v3927 = alloca ptr
  %v3929 = alloca %List
  %v3933 = alloca i64
  %v3942 = alloca i32
  %v3945 = alloca i64
  %v3954 = alloca ptr
  %v3963 = alloca ptr
  %v3971 = alloca ptr
  %v3979 = alloca ptr
  %v3987 = alloca ptr
  %v3996 = alloca ptr
  %v4011 = alloca ptr
  %v4014 = alloca ptr
  %v4018 = alloca ptr
  store ptr %a0, ptr %v3924
  br label %start
start:
  store %List zeroinitializer, ptr %v3925
  %t3926 = call ptr @"nv.j_dq"()
  store ptr %t3926, ptr %v3927
  call void @__niv_push(ptr %v3925, ptr %v3927, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t3928 = load ptr, ptr %v3924
  call void @nv_chars(ptr %v3929, ptr %t3928)
  %t3930 = load %List, ptr %v3929
  %t3931 = extractvalue %List %t3930, 0
  %t3932 = extractvalue %List %t3930, 2
  store i64 0, ptr %v3933
  br label %fhead3934
fhead3934:
  %t3938 = load i64, ptr %v3933
  %t3939 = icmp slt i64 %t3938, %t3931
  br i1 %t3939, label %fbody3935, label %fdone3937
fbody3935:
  %t3940 = getelementptr i32, ptr %t3932, i64 %t3938
  %t3941 = load i32, ptr %t3940
  store i32 %t3941, ptr %v3942
  %t3943 = load i32, ptr %v3942
  %t3944 = zext i32 %t3943 to i64
  store i64 %t3944, ptr %v3945
  %t3947 = load i64, ptr %v3945
  %t3948 = icmp eq i64 %t3947, 34
  br i1 %t3948, label %then3949, label %else3950
then3949:
  %t3951 = call ptr @"nv.j_bs"()
  %t3952 = call ptr @"nv.j_dq"()
  %t3953 = call ptr @__niv_cat(ptr %t3951, ptr %t3952)
  store ptr %t3953, ptr %v3954
  call void @__niv_push(ptr %v3925, ptr %v3954, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3950:
  br label %endif3946
endif3946:
  %t3956 = load i64, ptr %v3945
  %t3957 = icmp eq i64 %t3956, 92
  br i1 %t3957, label %then3958, label %else3959
then3958:
  %t3960 = call ptr @"nv.j_bs"()
  %t3961 = call ptr @"nv.j_bs"()
  %t3962 = call ptr @__niv_cat(ptr %t3960, ptr %t3961)
  store ptr %t3962, ptr %v3963
  call void @__niv_push(ptr %v3925, ptr %v3963, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3959:
  br label %endif3955
endif3955:
  %t3965 = load i64, ptr %v3945
  %t3966 = icmp eq i64 %t3965, 10
  br i1 %t3966, label %then3967, label %else3968
then3967:
  %t3969 = call ptr @"nv.j_bs"()
  %t3970 = call ptr @__niv_cat(ptr %t3969, ptr @.s171)
  store ptr %t3970, ptr %v3971
  call void @__niv_push(ptr %v3925, ptr %v3971, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3968:
  br label %endif3964
endif3964:
  %t3973 = load i64, ptr %v3945
  %t3974 = icmp eq i64 %t3973, 13
  br i1 %t3974, label %then3975, label %else3976
then3975:
  %t3977 = call ptr @"nv.j_bs"()
  %t3978 = call ptr @__niv_cat(ptr %t3977, ptr @.s186)
  store ptr %t3978, ptr %v3979
  call void @__niv_push(ptr %v3925, ptr %v3979, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3976:
  br label %endif3972
endif3972:
  %t3981 = load i64, ptr %v3945
  %t3982 = icmp eq i64 %t3981, 9
  br i1 %t3982, label %then3983, label %else3984
then3983:
  %t3985 = call ptr @"nv.j_bs"()
  %t3986 = call ptr @__niv_cat(ptr %t3985, ptr @.s187)
  store ptr %t3986, ptr %v3987
  call void @__niv_push(ptr %v3925, ptr %v3987, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3984:
  br label %endif3980
endif3980:
  %t3989 = load i64, ptr %v3945
  %t3990 = icmp slt i64 %t3989, 32
  br i1 %t3990, label %then3991, label %else3992
then3991:
  %t3993 = load i64, ptr %v3945
  %t3994 = call ptr @"nv.h_hex"(i64 %t3993)
  %t3995 = call ptr @__niv_cat(ptr @.s188, ptr %t3994)
  store ptr %t3995, ptr %v3996
  %t3997 = call ptr @"nv.j_bs"()
  %t3998 = call ptr @__niv_cat(ptr %t3997, ptr @.s189)
  %t3999 = load ptr, ptr %v3996
  %t4000 = load ptr, ptr %v3996
  %t4001 = call i64 @__niv_ulen(ptr %t4000)
  %t4003 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4001, i64 4)
  %t4002 = extractvalue { i64, i1 } %t4003, 0
  %t4004 = extractvalue { i64, i1 } %t4003, 1
  br i1 %t4004, label %szbad4005, label %szok4006
szbad4005:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4006:
  %t4007 = load ptr, ptr %v3996
  %t4008 = call i64 @__niv_ulen(ptr %t4007)
  %t4009 = call ptr @nv_slice(ptr %t3999, i64 %t4002, i64 %t4008)
  %t4010 = call ptr @__niv_cat(ptr %t3998, ptr %t4009)
  store ptr %t4010, ptr %v4011
  call void @__niv_push(ptr %v3925, ptr %v4011, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
else3992:
  br label %endif3988
endif3988:
  %t4012 = load i32, ptr %v3942
  %t4013 = call ptr @nv_chr_str(i32 %t4012)
  store ptr %t4013, ptr %v4014
  call void @__niv_push(ptr %v3925, ptr %v4014, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep3936
fstep3936:
  %t4015 = load i64, ptr %v3933
  %t4016 = add i64 %t4015, 1
  store i64 %t4016, ptr %v3933
  br label %fhead3934
fdone3937:
  %t4017 = call ptr @"nv.j_dq"()
  store ptr %t4017, ptr %v4018
  call void @__niv_push(ptr %v3925, ptr %v4018, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4019 = load %List, ptr %v3925
  %t4020 = call ptr @"join.String"(%List %t4019, ptr @.s2)
  ret ptr %t4020
}
define ptr @"nv.json_newline"(i1 %a0, i64 %a1) {
entry:
  %v4021 = alloca i1
  %v4022 = alloca i64
  %v4028 = alloca ptr
  store i1 %a0, ptr %v4021
  store i64 %a1, ptr %v4022
  br label %start
start:
  %t4024 = load i1, ptr %v4021
  %t4025 = xor i1 %t4024, true
  br i1 %t4025, label %then4026, label %else4027
then4026:
  ret ptr @.s2
else4027:
  br label %endif4023
endif4023:
  store ptr @.s191, ptr %v4028
  %t4029 = load ptr, ptr %v4028
  %t4030 = load i64, ptr %v4022
  %t4031 = call ptr @nv_repeat(ptr %t4029, i64 %t4030)
  %t4032 = call ptr @__niv_cat(ptr @.s190, ptr %t4031)
  ret ptr %t4032
}
define void @"nv.json_put"(%"S.Json" %a0, i1 %a1, i64 %a2, ptr %a3) {
entry:
  %v4033 = alloca %"S.Json"
  %v4034 = alloca i1
  %v4035 = alloca i64
  %v4042 = alloca ptr
  %v4050 = alloca i1
  %v4055 = alloca ptr
  %v4056 = alloca ptr
  %v4064 = alloca i64
  %v4067 = alloca ptr
  %v4075 = alloca double
  %v4084 = alloca ptr
  %v4087 = alloca ptr
  %v4095 = alloca ptr
  %v4098 = alloca ptr
  %v4106 = alloca %List
  %v4114 = alloca ptr
  %v4115 = alloca ptr
  %v4118 = alloca i64
  %v4119 = alloca i64
  %v4132 = alloca ptr
  %v4141 = alloca ptr
  %v4162 = alloca ptr
  %v4163 = alloca ptr
  %v4172 = alloca %List
  %v4174 = alloca %List
  %v4185 = alloca ptr
  %v4187 = alloca ptr
  %v4190 = alloca i64
  %v4191 = alloca i64
  %v4204 = alloca ptr
  %v4213 = alloca ptr
  %v4223 = alloca ptr
  %v4224 = alloca ptr
  %v4229 = alloca ptr
  %v4250 = alloca ptr
  %v4252 = alloca ptr
  store %"S.Json" %a0, ptr %v4033
  store i1 %a1, ptr %v4034
  store i64 %a2, ptr %v4035
  br label %start
start:
  %t4036 = load %"S.Json", ptr %v4033
  %t4040 = extractvalue %"S.Json" %t4036, 0
  %t4041 = icmp eq i32 %t4040, 0
  br i1 %t4041, label %mbody4038, label %mnext4039
mbody4038:
  store ptr @.s192, ptr %v4042
  call void @__niv_push(ptr %a3, ptr %v4042, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
mnext4039:
  br label %mend4037
mend4037:
  %t4043 = load %"S.Json", ptr %v4033
  %t4047 = extractvalue %"S.Json" %t4043, 0
  %t4048 = icmp eq i32 %t4047, 1
  %t4049 = extractvalue %"S.Json" %t4043, 1
  br i1 %t4048, label %mbody4045, label %mnext4046
mbody4045:
  store i1 %t4049, ptr %v4050
  %t4052 = load i1, ptr %v4050
  br i1 %t4052, label %then4053, label %else4054
then4053:
  store ptr @.s167, ptr %v4055
  call void @__niv_push(ptr %a3, ptr %v4055, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4051
else4054:
  store ptr @.s172, ptr %v4056
  call void @__niv_push(ptr %a3, ptr %v4056, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4051
endif4051:
  ret void
mnext4046:
  br label %mend4044
mend4044:
  %t4057 = load %"S.Json", ptr %v4033
  %t4061 = extractvalue %"S.Json" %t4057, 0
  %t4062 = icmp eq i32 %t4061, 2
  %t4063 = extractvalue %"S.Json" %t4057, 2
  br i1 %t4062, label %mbody4059, label %mnext4060
mbody4059:
  store i64 %t4063, ptr %v4064
  %t4065 = load i64, ptr %v4064
  %t4066 = call ptr @__niv_int_str(i64 %t4065)
  store ptr %t4066, ptr %v4067
  call void @__niv_push(ptr %a3, ptr %v4067, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
mnext4060:
  br label %mend4058
mend4058:
  %t4068 = load %"S.Json", ptr %v4033
  %t4072 = extractvalue %"S.Json" %t4068, 0
  %t4073 = icmp eq i32 %t4072, 3
  %t4074 = extractvalue %"S.Json" %t4068, 3
  br i1 %t4073, label %mbody4070, label %mnext4071
mbody4070:
  store double %t4074, ptr %v4075
  %t4077 = load double, ptr %v4075
  %t4078 = load double, ptr %v4075
  %t4079 = fsub double %t4077, %t4078
  %t4080 = call double @strtod(ptr @.s73, ptr null)
  %t4081 = fcmp une double %t4079, %t4080
  br i1 %t4081, label %then4082, label %else4083
then4082:
  store ptr @.s192, ptr %v4084
  call void @__niv_push(ptr %a3, ptr %v4084, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4076
else4083:
  %t4085 = load double, ptr %v4075
  %t4086 = call ptr @__niv_f64_str(double %t4085)
  store ptr %t4086, ptr %v4087
  call void @__niv_push(ptr %a3, ptr %v4087, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4076
endif4076:
  ret void
mnext4071:
  br label %mend4069
mend4069:
  %t4088 = load %"S.Json", ptr %v4033
  %t4092 = extractvalue %"S.Json" %t4088, 0
  %t4093 = icmp eq i32 %t4092, 4
  %t4094 = extractvalue %"S.Json" %t4088, 4
  br i1 %t4093, label %mbody4090, label %mnext4091
mbody4090:
  store ptr %t4094, ptr %v4095
  %t4096 = load ptr, ptr %v4095
  %t4097 = call ptr @"nv.json_quote"(ptr %t4096)
  store ptr %t4097, ptr %v4098
  call void @__niv_push(ptr %a3, ptr %v4098, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
mnext4091:
  br label %mend4089
mend4089:
  %t4099 = load %"S.Json", ptr %v4033
  %t4103 = extractvalue %"S.Json" %t4099, 0
  %t4104 = icmp eq i32 %t4103, 5
  %t4105 = extractvalue %"S.Json" %t4099, 5
  br i1 %t4104, label %mbody4101, label %mnext4102
mbody4101:
  %t4107 = call %List @"clone.List_of_Json"(%List %t4105)
  store %List %t4107, ptr %v4106
  %t4109 = load %List, ptr %v4106
  %t4110 = extractvalue %List %t4109, 0
  %t4111 = icmp eq i64 %t4110, 0
  br i1 %t4111, label %then4112, label %else4113
then4112:
  store ptr @.s193, ptr %v4114
  call void @__niv_push(ptr %a3, ptr %v4114, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
else4113:
  br label %endif4108
endif4108:
  store ptr @.s194, ptr %v4115
  call void @__niv_push(ptr %a3, ptr %v4115, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4116 = load %List, ptr %v4106
  %t4117 = extractvalue %List %t4116, 0
  store i64 0, ptr %v4118
  store i64 %t4117, ptr %v4119
  br label %chead4120
chead4120:
  %t4124 = load i64, ptr %v4118
  %t4125 = load i64, ptr %v4119
  %t4126 = icmp slt i64 %t4124, %t4125
  br i1 %t4126, label %cbody4121, label %cdone4123
cbody4121:
  %t4128 = load i64, ptr %v4118
  %t4129 = icmp sgt i64 %t4128, 0
  br i1 %t4129, label %then4130, label %else4131
then4130:
  store ptr @.s195, ptr %v4132
  call void @__niv_push(ptr %a3, ptr %v4132, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4127
else4131:
  br label %endif4127
endif4127:
  %t4133 = load i1, ptr %v4034
  %t4134 = load i64, ptr %v4035
  %t4136 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4134, i64 1)
  %t4135 = extractvalue { i64, i1 } %t4136, 0
  %t4137 = extractvalue { i64, i1 } %t4136, 1
  br i1 %t4137, label %szbad4138, label %szok4139
szbad4138:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4139:
  %t4140 = call ptr @"nv.json_newline"(i1 %t4133, i64 %t4135)
  store ptr %t4140, ptr %v4141
  call void @__niv_push(ptr %a3, ptr %v4141, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4142 = load i64, ptr %v4118
  %t4143 = getelementptr %List, ptr %v4106, i32 0, i32 0
  %t4144 = load i64, ptr %t4143
  %t4145 = call i64 @__niv_idx(i64 %t4144, i64 %t4142, ptr @.s196)
  %t4146 = getelementptr %List, ptr %v4106, i32 0, i32 2
  %t4147 = load ptr, ptr %t4146
  %t4148 = getelementptr %"S.Json", ptr %t4147, i64 %t4145
  %t4149 = load %"S.Json", ptr %t4148
  %t4150 = load i1, ptr %v4034
  %t4151 = load i64, ptr %v4035
  %t4153 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4151, i64 1)
  %t4152 = extractvalue { i64, i1 } %t4153, 0
  %t4154 = extractvalue { i64, i1 } %t4153, 1
  br i1 %t4154, label %szbad4155, label %szok4156
szbad4155:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4156:
  call void @"nv.json_put"(%"S.Json" %t4149, i1 %t4150, i64 %t4152, ptr %a3)
  br label %cstep4122
cstep4122:
  %t4157 = load i64, ptr %v4118
  %t4158 = add i64 %t4157, 1
  store i64 %t4158, ptr %v4118
  br label %chead4120
cdone4123:
  %t4159 = load i1, ptr %v4034
  %t4160 = load i64, ptr %v4035
  %t4161 = call ptr @"nv.json_newline"(i1 %t4159, i64 %t4160)
  store ptr %t4161, ptr %v4162
  call void @__niv_push(ptr %a3, ptr %v4162, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s197, ptr %v4163
  call void @__niv_push(ptr %a3, ptr %v4163, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
mnext4102:
  br label %mend4100
mend4100:
  %t4164 = load %"S.Json", ptr %v4033
  %t4168 = extractvalue %"S.Json" %t4164, 0
  %t4169 = icmp eq i32 %t4168, 6
  %t4170 = extractvalue %"S.Json" %t4164, 6
  %t4171 = extractvalue %"S.Json" %t4164, 7
  br i1 %t4169, label %mbody4166, label %mnext4167
mbody4166:
  %t4173 = call %List @"clone.List_of_String"(%List %t4170)
  store %List %t4173, ptr %v4172
  %t4175 = call %List @"clone.List_of_Json"(%List %t4171)
  store %List %t4175, ptr %v4174
  %t4177 = load %List, ptr %v4172
  %t4178 = extractvalue %List %t4177, 0
  %t4179 = icmp eq i64 %t4178, 0
  br i1 %t4179, label %then4180, label %else4181
then4180:
  %t4182 = call ptr @"nv.j_lb"()
  %t4183 = call ptr @"nv.j_rb"()
  %t4184 = call ptr @__niv_cat(ptr %t4182, ptr %t4183)
  store ptr %t4184, ptr %v4185
  call void @__niv_push(ptr %a3, ptr %v4185, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  ret void
else4181:
  br label %endif4176
endif4176:
  %t4186 = call ptr @"nv.j_lb"()
  store ptr %t4186, ptr %v4187
  call void @__niv_push(ptr %a3, ptr %v4187, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4188 = load %List, ptr %v4172
  %t4189 = extractvalue %List %t4188, 0
  store i64 0, ptr %v4190
  store i64 %t4189, ptr %v4191
  br label %chead4192
chead4192:
  %t4196 = load i64, ptr %v4190
  %t4197 = load i64, ptr %v4191
  %t4198 = icmp slt i64 %t4196, %t4197
  br i1 %t4198, label %cbody4193, label %cdone4195
cbody4193:
  %t4200 = load i64, ptr %v4190
  %t4201 = icmp sgt i64 %t4200, 0
  br i1 %t4201, label %then4202, label %else4203
then4202:
  store ptr @.s195, ptr %v4204
  call void @__niv_push(ptr %a3, ptr %v4204, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4199
else4203:
  br label %endif4199
endif4199:
  %t4205 = load i1, ptr %v4034
  %t4206 = load i64, ptr %v4035
  %t4208 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4206, i64 1)
  %t4207 = extractvalue { i64, i1 } %t4208, 0
  %t4209 = extractvalue { i64, i1 } %t4208, 1
  br i1 %t4209, label %szbad4210, label %szok4211
szbad4210:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4211:
  %t4212 = call ptr @"nv.json_newline"(i1 %t4205, i64 %t4207)
  store ptr %t4212, ptr %v4213
  call void @__niv_push(ptr %a3, ptr %v4213, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4214 = load i64, ptr %v4190
  %t4215 = getelementptr %List, ptr %v4172, i32 0, i32 0
  %t4216 = load i64, ptr %t4215
  %t4217 = call i64 @__niv_idx(i64 %t4216, i64 %t4214, ptr @.s198)
  %t4218 = getelementptr %List, ptr %v4172, i32 0, i32 2
  %t4219 = load ptr, ptr %t4218
  %t4220 = getelementptr ptr, ptr %t4219, i64 %t4217
  %t4221 = load ptr, ptr %t4220
  %t4222 = call ptr @"nv.json_quote"(ptr %t4221)
  store ptr %t4222, ptr %v4223
  call void @__niv_push(ptr %a3, ptr %v4223, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store ptr @.s68, ptr %v4224
  call void @__niv_push(ptr %a3, ptr %v4224, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4226 = load i1, ptr %v4034
  br i1 %t4226, label %then4227, label %else4228
then4227:
  store ptr @.s66, ptr %v4229
  call void @__niv_push(ptr %a3, ptr %v4229, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif4225
else4228:
  br label %endif4225
endif4225:
  %t4230 = load i64, ptr %v4190
  %t4231 = getelementptr %List, ptr %v4174, i32 0, i32 0
  %t4232 = load i64, ptr %t4231
  %t4233 = call i64 @__niv_idx(i64 %t4232, i64 %t4230, ptr @.s199)
  %t4234 = getelementptr %List, ptr %v4174, i32 0, i32 2
  %t4235 = load ptr, ptr %t4234
  %t4236 = getelementptr %"S.Json", ptr %t4235, i64 %t4233
  %t4237 = load %"S.Json", ptr %t4236
  %t4238 = load i1, ptr %v4034
  %t4239 = load i64, ptr %v4035
  %t4241 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4239, i64 1)
  %t4240 = extractvalue { i64, i1 } %t4241, 0
  %t4242 = extractvalue { i64, i1 } %t4241, 1
  br i1 %t4242, label %szbad4243, label %szok4244
szbad4243:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4244:
  call void @"nv.json_put"(%"S.Json" %t4237, i1 %t4238, i64 %t4240, ptr %a3)
  br label %cstep4194
cstep4194:
  %t4245 = load i64, ptr %v4190
  %t4246 = add i64 %t4245, 1
  store i64 %t4246, ptr %v4190
  br label %chead4192
cdone4195:
  %t4247 = load i1, ptr %v4034
  %t4248 = load i64, ptr %v4035
  %t4249 = call ptr @"nv.json_newline"(i1 %t4247, i64 %t4248)
  store ptr %t4249, ptr %v4250
  call void @__niv_push(ptr %a3, ptr %v4250, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4251 = call ptr @"nv.j_rb"()
  store ptr %t4251, ptr %v4252
  call void @__niv_push(ptr %a3, ptr %v4252, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %mend4165
mnext4167:
  br label %mend4165
mend4165:
  ret void
}
define ptr @"nv.json_text"(%"S.Json" %a0, i1 %a1) {
entry:
  %v4253 = alloca %"S.Json"
  %v4254 = alloca i1
  %v4255 = alloca %List
  store %"S.Json" %a0, ptr %v4253
  store i1 %a1, ptr %v4254
  br label %start
start:
  store %List zeroinitializer, ptr %v4255
  %t4256 = load %"S.Json", ptr %v4253
  %t4257 = load i1, ptr %v4254
  call void @"nv.json_put"(%"S.Json" %t4256, i1 %t4257, i64 0, ptr %v4255)
  %t4258 = load %List, ptr %v4255
  %t4259 = call ptr @"join.String"(%List %t4258, ptr @.s2)
  ret ptr %t4259
}
define i64 @"nv.jp_at"(ptr %a0, i64 %a1) {
entry:
  %v4260 = alloca i64
  %v4264 = alloca i1
  store i64 %a1, ptr %v4260
  br label %start
start:
  %t4262 = load i64, ptr %v4260
  %t4263 = icmp slt i64 %t4262, 0
  store i1 %t4263, ptr %v4264
  br i1 %t4263, label %done4266, label %rhs4265
rhs4265:
  %t4267 = load i64, ptr %v4260
  %t4268 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4269 = load %List, ptr %t4268
  %t4270 = extractvalue %List %t4269, 0
  %t4271 = icmp sge i64 %t4267, %t4270
  store i1 %t4271, ptr %v4264
  br label %done4266
done4266:
  %t4272 = load i1, ptr %v4264
  br i1 %t4272, label %then4273, label %else4274
then4273:
  %t4275 = sub i64 0, 1
  ret i64 %t4275
else4274:
  br label %endif4261
endif4261:
  %t4276 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4277 = load i64, ptr %v4260
  %t4278 = getelementptr %List, ptr %t4276, i32 0, i32 0
  %t4279 = load i64, ptr %t4278
  %t4280 = call i64 @__niv_idx(i64 %t4279, i64 %t4277, ptr @.s200)
  %t4281 = getelementptr %List, ptr %t4276, i32 0, i32 2
  %t4282 = load ptr, ptr %t4281
  %t4283 = getelementptr i32, ptr %t4282, i64 %t4280
  %t4284 = load i32, ptr %t4283
  %t4285 = zext i32 %t4284 to i64
  ret i64 %t4285
}
define void @"nv.jp_fail"(ptr %a0, ptr %a1) {
entry:
  %v4286 = alloca ptr
  %v4294 = alloca i64
  %v4295 = alloca i64
  %v4296 = alloca i64
  %v4304 = alloca i1
  store ptr %a1, ptr %v4286
  br label %start
start:
  %t4288 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t4289 = load ptr, ptr %t4288
  %t4291 = call i32 @strcmp(ptr %t4289, ptr @.s2)
  %t4290 = icmp ne i32 %t4291, 0
  br i1 %t4290, label %then4292, label %else4293
then4292:
  ret void
else4293:
  br label %endif4287
endif4287:
  store i64 1, ptr %v4294
  store i64 1, ptr %v4295
  store i64 0, ptr %v4296
  br label %head4297
head4297:
  %t4300 = load i64, ptr %v4296
  %t4301 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4302 = load i64, ptr %t4301
  %t4303 = icmp slt i64 %t4300, %t4302
  store i1 %t4303, ptr %v4304
  br i1 %t4303, label %rhs4305, label %done4306
rhs4305:
  %t4307 = load i64, ptr %v4296
  %t4308 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4309 = load %List, ptr %t4308
  %t4310 = extractvalue %List %t4309, 0
  %t4311 = icmp slt i64 %t4307, %t4310
  store i1 %t4311, ptr %v4304
  br label %done4306
done4306:
  %t4312 = load i1, ptr %v4304
  br i1 %t4312, label %body4298, label %done4299
body4298:
  %t4314 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4315 = load i64, ptr %v4296
  %t4316 = getelementptr %List, ptr %t4314, i32 0, i32 0
  %t4317 = load i64, ptr %t4316
  %t4318 = call i64 @__niv_idx(i64 %t4317, i64 %t4315, ptr @.s200)
  %t4319 = getelementptr %List, ptr %t4314, i32 0, i32 2
  %t4320 = load ptr, ptr %t4319
  %t4321 = getelementptr i32, ptr %t4320, i64 %t4318
  %t4322 = load i32, ptr %t4321
  %t4323 = zext i32 %t4322 to i64
  %t4324 = icmp eq i64 %t4323, 10
  br i1 %t4324, label %then4325, label %else4326
then4325:
  %t4327 = load i64, ptr %v4294
  %t4329 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4327, i64 1)
  %t4328 = extractvalue { i64, i1 } %t4329, 0
  %t4330 = extractvalue { i64, i1 } %t4329, 1
  br i1 %t4330, label %szbad4331, label %szok4332
szbad4331:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4332:
  store i64 %t4328, ptr %v4294
  store i64 1, ptr %v4295
  br label %endif4313
else4326:
  %t4333 = load i64, ptr %v4295
  %t4335 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4333, i64 1)
  %t4334 = extractvalue { i64, i1 } %t4335, 0
  %t4336 = extractvalue { i64, i1 } %t4335, 1
  br i1 %t4336, label %szbad4337, label %szok4338
szbad4337:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4338:
  store i64 %t4334, ptr %v4295
  br label %endif4313
endif4313:
  %t4339 = load i64, ptr %v4296
  %t4341 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4339, i64 1)
  %t4340 = extractvalue { i64, i1 } %t4341, 0
  %t4342 = extractvalue { i64, i1 } %t4341, 1
  br i1 %t4342, label %szbad4343, label %szok4344
szbad4343:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4344:
  store i64 %t4340, ptr %v4296
  br label %head4297
done4299:
  %t4345 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t4346 = load i64, ptr %v4294
  %t4347 = call ptr @__niv_int_str(i64 %t4346)
  %t4348 = call ptr @__niv_cat(ptr @.s201, ptr %t4347)
  %t4349 = call ptr @__niv_cat(ptr %t4348, ptr @.s202)
  %t4350 = load i64, ptr %v4295
  %t4351 = call ptr @__niv_int_str(i64 %t4350)
  %t4352 = call ptr @__niv_cat(ptr %t4349, ptr %t4351)
  %t4353 = call ptr @__niv_cat(ptr %t4352, ptr @.s203)
  %t4354 = load ptr, ptr %v4286
  %t4355 = call ptr @__niv_cat(ptr %t4353, ptr %t4354)
  store ptr %t4355, ptr %t4345
  ret void
}
define i1 @"nv.jp_space"(i64 %a0) {
entry:
  %v4356 = alloca i64
  %v4360 = alloca i1
  %v4365 = alloca i1
  %v4372 = alloca i1
  %v4378 = alloca i1
  %v4384 = alloca i1
  %v4395 = alloca i1
  %v4405 = alloca i1
  %v4411 = alloca i1
  %v4417 = alloca i1
  %v4423 = alloca i1
  store i64 %a0, ptr %v4356
  br label %start
start:
  %t4358 = load i64, ptr %v4356
  %t4359 = icmp eq i64 %t4358, 32
  store i1 %t4359, ptr %v4360
  br i1 %t4359, label %done4362, label %rhs4361
rhs4361:
  %t4363 = load i64, ptr %v4356
  %t4364 = icmp sge i64 %t4363, 9
  store i1 %t4364, ptr %v4365
  br i1 %t4364, label %rhs4366, label %done4367
rhs4366:
  %t4368 = load i64, ptr %v4356
  %t4369 = icmp sle i64 %t4368, 13
  store i1 %t4369, ptr %v4365
  br label %done4367
done4367:
  %t4370 = load i1, ptr %v4365
  store i1 %t4370, ptr %v4360
  br label %done4362
done4362:
  %t4371 = load i1, ptr %v4360
  store i1 %t4371, ptr %v4372
  br i1 %t4371, label %done4374, label %rhs4373
rhs4373:
  %t4375 = load i64, ptr %v4356
  %t4376 = icmp eq i64 %t4375, 133
  store i1 %t4376, ptr %v4372
  br label %done4374
done4374:
  %t4377 = load i1, ptr %v4372
  store i1 %t4377, ptr %v4378
  br i1 %t4377, label %done4380, label %rhs4379
rhs4379:
  %t4381 = load i64, ptr %v4356
  %t4382 = icmp eq i64 %t4381, 160
  store i1 %t4382, ptr %v4378
  br label %done4380
done4380:
  %t4383 = load i1, ptr %v4378
  store i1 %t4383, ptr %v4384
  br i1 %t4383, label %done4386, label %rhs4385
rhs4385:
  %t4387 = load i64, ptr %v4356
  %t4388 = icmp eq i64 %t4387, 5760
  store i1 %t4388, ptr %v4384
  br label %done4386
done4386:
  %t4389 = load i1, ptr %v4384
  br i1 %t4389, label %then4390, label %else4391
then4390:
  ret i1 true
else4391:
  br label %endif4357
endif4357:
  %t4393 = load i64, ptr %v4356
  %t4394 = icmp sge i64 %t4393, 8192
  store i1 %t4394, ptr %v4395
  br i1 %t4394, label %rhs4396, label %done4397
rhs4396:
  %t4398 = load i64, ptr %v4356
  %t4399 = icmp sle i64 %t4398, 8202
  store i1 %t4399, ptr %v4395
  br label %done4397
done4397:
  %t4400 = load i1, ptr %v4395
  br i1 %t4400, label %then4401, label %else4402
then4401:
  ret i1 true
else4402:
  br label %endif4392
endif4392:
  %t4403 = load i64, ptr %v4356
  %t4404 = icmp eq i64 %t4403, 8232
  store i1 %t4404, ptr %v4405
  br i1 %t4404, label %done4407, label %rhs4406
rhs4406:
  %t4408 = load i64, ptr %v4356
  %t4409 = icmp eq i64 %t4408, 8233
  store i1 %t4409, ptr %v4405
  br label %done4407
done4407:
  %t4410 = load i1, ptr %v4405
  store i1 %t4410, ptr %v4411
  br i1 %t4410, label %done4413, label %rhs4412
rhs4412:
  %t4414 = load i64, ptr %v4356
  %t4415 = icmp eq i64 %t4414, 8239
  store i1 %t4415, ptr %v4411
  br label %done4413
done4413:
  %t4416 = load i1, ptr %v4411
  store i1 %t4416, ptr %v4417
  br i1 %t4416, label %done4419, label %rhs4418
rhs4418:
  %t4420 = load i64, ptr %v4356
  %t4421 = icmp eq i64 %t4420, 8287
  store i1 %t4421, ptr %v4417
  br label %done4419
done4419:
  %t4422 = load i1, ptr %v4417
  store i1 %t4422, ptr %v4423
  br i1 %t4422, label %done4425, label %rhs4424
rhs4424:
  %t4426 = load i64, ptr %v4356
  %t4427 = icmp eq i64 %t4426, 12288
  store i1 %t4427, ptr %v4423
  br label %done4425
done4425:
  %t4428 = load i1, ptr %v4423
  ret i1 %t4428
}
define void @"nv.jp_ws"(ptr %a0) {
entry:
  %v4438 = alloca i1
  br label %start
start:
  br label %head4429
head4429:
  %t4432 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4433 = load i64, ptr %t4432
  %t4434 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4435 = load %List, ptr %t4434
  %t4436 = extractvalue %List %t4435, 0
  %t4437 = icmp slt i64 %t4433, %t4436
  store i1 %t4437, ptr %v4438
  br i1 %t4437, label %rhs4439, label %done4440
rhs4439:
  %t4441 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4442 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4443 = load i64, ptr %t4442
  %t4444 = getelementptr %List, ptr %t4441, i32 0, i32 0
  %t4445 = load i64, ptr %t4444
  %t4446 = call i64 @__niv_idx(i64 %t4445, i64 %t4443, ptr @.s200)
  %t4447 = getelementptr %List, ptr %t4441, i32 0, i32 2
  %t4448 = load ptr, ptr %t4447
  %t4449 = getelementptr i32, ptr %t4448, i64 %t4446
  %t4450 = load i32, ptr %t4449
  %t4451 = zext i32 %t4450 to i64
  %t4452 = call i1 @"nv.jp_space"(i64 %t4451)
  store i1 %t4452, ptr %v4438
  br label %done4440
done4440:
  %t4453 = load i1, ptr %v4438
  br i1 %t4453, label %body4430, label %done4431
body4430:
  %t4454 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4455 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4456 = load i64, ptr %t4455
  %t4458 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4456, i64 1)
  %t4457 = extractvalue { i64, i1 } %t4458, 0
  %t4459 = extractvalue { i64, i1 } %t4458, 1
  br i1 %t4459, label %szbad4460, label %szok4461
szbad4460:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4461:
  store i64 %t4457, ptr %t4454
  br label %head4429
done4431:
  ret void
}
define i1 @"nv.jp_word"(ptr %a0, ptr %a1) {
entry:
  %v4462 = alloca ptr
  %v4464 = alloca %List
  %v4466 = alloca %List
  %v4467 = alloca i64
  store ptr %a1, ptr %v4462
  br label %start
start:
  %t4463 = load ptr, ptr %v4462
  call void @nv_chars(ptr %v4464, ptr %t4463)
  %t4465 = load %List, ptr %v4464
  store %List %t4465, ptr %v4466
  store i64 0, ptr %v4467
  br label %head4468
head4468:
  %t4471 = load i64, ptr %v4467
  %t4472 = load %List, ptr %v4466
  %t4473 = extractvalue %List %t4472, 0
  %t4474 = icmp slt i64 %t4471, %t4473
  br i1 %t4474, label %body4469, label %done4470
body4469:
  %t4476 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4477 = load i64, ptr %t4476
  %t4478 = load i64, ptr %v4467
  %t4480 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4477, i64 %t4478)
  %t4479 = extractvalue { i64, i1 } %t4480, 0
  %t4481 = extractvalue { i64, i1 } %t4480, 1
  br i1 %t4481, label %szbad4482, label %szok4483
szbad4482:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4483:
  %t4484 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4485 = load %List, ptr %t4484
  %t4486 = extractvalue %List %t4485, 0
  %t4487 = icmp sge i64 %t4479, %t4486
  br i1 %t4487, label %then4488, label %else4489
then4488:
  ret i1 false
else4489:
  br label %endif4475
endif4475:
  %t4491 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4492 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4493 = load i64, ptr %t4492
  %t4494 = load i64, ptr %v4467
  %t4496 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4493, i64 %t4494)
  %t4495 = extractvalue { i64, i1 } %t4496, 0
  %t4497 = extractvalue { i64, i1 } %t4496, 1
  br i1 %t4497, label %szbad4498, label %szok4499
szbad4498:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4499:
  %t4500 = getelementptr %List, ptr %t4491, i32 0, i32 0
  %t4501 = load i64, ptr %t4500
  %t4502 = call i64 @__niv_idx(i64 %t4501, i64 %t4495, ptr @.s200)
  %t4503 = getelementptr %List, ptr %t4491, i32 0, i32 2
  %t4504 = load ptr, ptr %t4503
  %t4505 = getelementptr i32, ptr %t4504, i64 %t4502
  %t4506 = load i32, ptr %t4505
  %t4507 = load i64, ptr %v4467
  %t4508 = getelementptr %List, ptr %v4466, i32 0, i32 0
  %t4509 = load i64, ptr %t4508
  %t4510 = call i64 @__niv_idx(i64 %t4509, i64 %t4507, ptr @.s204)
  %t4511 = getelementptr %List, ptr %v4466, i32 0, i32 2
  %t4512 = load ptr, ptr %t4511
  %t4513 = getelementptr i32, ptr %t4512, i64 %t4510
  %t4514 = load i32, ptr %t4513
  %t4515 = icmp ne i32 %t4506, %t4514
  br i1 %t4515, label %then4516, label %else4517
then4516:
  ret i1 false
else4517:
  br label %endif4490
endif4490:
  %t4518 = load i64, ptr %v4467
  %t4520 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4518, i64 1)
  %t4519 = extractvalue { i64, i1 } %t4520, 0
  %t4521 = extractvalue { i64, i1 } %t4520, 1
  br i1 %t4521, label %szbad4522, label %szok4523
szbad4522:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4523:
  store i64 %t4519, ptr %v4467
  br label %head4468
done4470:
  %t4524 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4525 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4526 = load i64, ptr %t4525
  %t4527 = load %List, ptr %v4466
  %t4528 = extractvalue %List %t4527, 0
  %t4530 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4526, i64 %t4528)
  %t4529 = extractvalue { i64, i1 } %t4530, 0
  %t4531 = extractvalue { i64, i1 } %t4530, 1
  br i1 %t4531, label %szbad4532, label %szok4533
szbad4532:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4533:
  store i64 %t4529, ptr %t4524
  ret i1 true
}
define i64 @"nv.jp_hex"(i64 %a0) {
entry:
  %v4534 = alloca i64
  %v4538 = alloca i1
  %v4555 = alloca i1
  %v4572 = alloca i1
  store i64 %a0, ptr %v4534
  br label %start
start:
  %t4536 = load i64, ptr %v4534
  %t4537 = icmp sge i64 %t4536, 48
  store i1 %t4537, ptr %v4538
  br i1 %t4537, label %rhs4539, label %done4540
rhs4539:
  %t4541 = load i64, ptr %v4534
  %t4542 = icmp sle i64 %t4541, 57
  store i1 %t4542, ptr %v4538
  br label %done4540
done4540:
  %t4543 = load i1, ptr %v4538
  br i1 %t4543, label %then4544, label %else4545
then4544:
  %t4546 = load i64, ptr %v4534
  %t4548 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4546, i64 48)
  %t4547 = extractvalue { i64, i1 } %t4548, 0
  %t4549 = extractvalue { i64, i1 } %t4548, 1
  br i1 %t4549, label %szbad4550, label %szok4551
szbad4550:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4551:
  ret i64 %t4547
else4545:
  br label %endif4535
endif4535:
  %t4553 = load i64, ptr %v4534
  %t4554 = icmp sge i64 %t4553, 97
  store i1 %t4554, ptr %v4555
  br i1 %t4554, label %rhs4556, label %done4557
rhs4556:
  %t4558 = load i64, ptr %v4534
  %t4559 = icmp sle i64 %t4558, 102
  store i1 %t4559, ptr %v4555
  br label %done4557
done4557:
  %t4560 = load i1, ptr %v4555
  br i1 %t4560, label %then4561, label %else4562
then4561:
  %t4563 = load i64, ptr %v4534
  %t4565 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4563, i64 87)
  %t4564 = extractvalue { i64, i1 } %t4565, 0
  %t4566 = extractvalue { i64, i1 } %t4565, 1
  br i1 %t4566, label %szbad4567, label %szok4568
szbad4567:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4568:
  ret i64 %t4564
else4562:
  br label %endif4552
endif4552:
  %t4570 = load i64, ptr %v4534
  %t4571 = icmp sge i64 %t4570, 65
  store i1 %t4571, ptr %v4572
  br i1 %t4571, label %rhs4573, label %done4574
rhs4573:
  %t4575 = load i64, ptr %v4534
  %t4576 = icmp sle i64 %t4575, 70
  store i1 %t4576, ptr %v4572
  br label %done4574
done4574:
  %t4577 = load i1, ptr %v4572
  br i1 %t4577, label %then4578, label %else4579
then4578:
  %t4580 = load i64, ptr %v4534
  %t4582 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4580, i64 55)
  %t4581 = extractvalue { i64, i1 } %t4582, 0
  %t4583 = extractvalue { i64, i1 } %t4582, 1
  br i1 %t4583, label %szbad4584, label %szok4585
szbad4584:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4585:
  ret i64 %t4581
else4579:
  br label %endif4569
endif4569:
  %t4586 = sub i64 0, 1
  ret i64 %t4586
}
define ptr @"nv.jp_string"(ptr %a0) {
entry:
  %v4595 = alloca %List
  %v4615 = alloca i32
  %v4618 = alloca i64
  %v4641 = alloca ptr
  %v4642 = alloca i64
  %v4676 = alloca ptr
  %v4682 = alloca ptr
  %v4688 = alloca ptr
  %v4696 = alloca ptr
  %v4704 = alloca ptr
  %v4708 = alloca i1
  %v4714 = alloca i1
  %v4725 = alloca ptr
  %v4731 = alloca i64
  %v4732 = alloca i64
  %v4733 = alloca i1
  %v4736 = alloca i64
  %v4749 = alloca i1
  %v4769 = alloca i64
  %v4810 = alloca i1
  %v4816 = alloca i1
  %v4821 = alloca i1
  %v4844 = alloca ptr
  br label %start
start:
  %t4587 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4588 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4589 = load i64, ptr %t4588
  %t4591 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4589, i64 1)
  %t4590 = extractvalue { i64, i1 } %t4591, 0
  %t4592 = extractvalue { i64, i1 } %t4591, 1
  br i1 %t4592, label %szbad4593, label %szok4594
szbad4593:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4594:
  store i64 %t4590, ptr %t4587
  store %List zeroinitializer, ptr %v4595
  br label %head4596
head4596:
  %t4599 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4600 = load i64, ptr %t4599
  %t4601 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4602 = load %List, ptr %t4601
  %t4603 = extractvalue %List %t4602, 0
  %t4604 = icmp slt i64 %t4600, %t4603
  br i1 %t4604, label %body4597, label %done4598
body4597:
  %t4605 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4606 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4607 = load i64, ptr %t4606
  %t4608 = getelementptr %List, ptr %t4605, i32 0, i32 0
  %t4609 = load i64, ptr %t4608
  %t4610 = call i64 @__niv_idx(i64 %t4609, i64 %t4607, ptr @.s200)
  %t4611 = getelementptr %List, ptr %t4605, i32 0, i32 2
  %t4612 = load ptr, ptr %t4611
  %t4613 = getelementptr i32, ptr %t4612, i64 %t4610
  %t4614 = load i32, ptr %t4613
  store i32 %t4614, ptr %v4615
  %t4616 = load i32, ptr %v4615
  %t4617 = zext i32 %t4616 to i64
  store i64 %t4617, ptr %v4618
  %t4619 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4620 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4621 = load i64, ptr %t4620
  %t4623 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4621, i64 1)
  %t4622 = extractvalue { i64, i1 } %t4623, 0
  %t4624 = extractvalue { i64, i1 } %t4623, 1
  br i1 %t4624, label %szbad4625, label %szok4626
szbad4625:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4626:
  store i64 %t4622, ptr %t4619
  %t4628 = load i64, ptr %v4618
  %t4629 = icmp eq i64 %t4628, 34
  br i1 %t4629, label %then4630, label %else4631
then4630:
  %t4632 = load %List, ptr %v4595
  %t4633 = call ptr @"join.String"(%List %t4632, ptr @.s2)
  ret ptr %t4633
else4631:
  br label %endif4627
endif4627:
  %t4635 = load i64, ptr %v4618
  %t4636 = icmp ne i64 %t4635, 92
  br i1 %t4636, label %then4637, label %else4638
then4637:
  %t4639 = load i32, ptr %v4615
  %t4640 = call ptr @nv_chr_str(i32 %t4639)
  store ptr %t4640, ptr %v4641
  call void @__niv_push(ptr %v4595, ptr %v4641, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4638:
  br label %endif4634
endif4634:
  store i64 32, ptr %v4642
  %t4644 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4645 = load i64, ptr %t4644
  %t4646 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4647 = load %List, ptr %t4646
  %t4648 = extractvalue %List %t4647, 0
  %t4649 = icmp slt i64 %t4645, %t4648
  br i1 %t4649, label %then4650, label %else4651
then4650:
  %t4652 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4653 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4654 = load i64, ptr %t4653
  %t4655 = getelementptr %List, ptr %t4652, i32 0, i32 0
  %t4656 = load i64, ptr %t4655
  %t4657 = call i64 @__niv_idx(i64 %t4656, i64 %t4654, ptr @.s200)
  %t4658 = getelementptr %List, ptr %t4652, i32 0, i32 2
  %t4659 = load ptr, ptr %t4658
  %t4660 = getelementptr i32, ptr %t4659, i64 %t4657
  %t4661 = load i32, ptr %t4660
  %t4662 = zext i32 %t4661 to i64
  store i64 %t4662, ptr %v4642
  br label %endif4643
else4651:
  br label %endif4643
endif4643:
  %t4663 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4664 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4665 = load i64, ptr %t4664
  %t4667 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4665, i64 1)
  %t4666 = extractvalue { i64, i1 } %t4667, 0
  %t4668 = extractvalue { i64, i1 } %t4667, 1
  br i1 %t4668, label %szbad4669, label %szok4670
szbad4669:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4670:
  store i64 %t4666, ptr %t4663
  %t4672 = load i64, ptr %v4642
  %t4673 = icmp eq i64 %t4672, 110
  br i1 %t4673, label %then4674, label %else4675
then4674:
  store ptr @.s190, ptr %v4676
  call void @__niv_push(ptr %v4595, ptr %v4676, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4675:
  br label %endif4671
endif4671:
  %t4678 = load i64, ptr %v4642
  %t4679 = icmp eq i64 %t4678, 116
  br i1 %t4679, label %then4680, label %else4681
then4680:
  store ptr @.s205, ptr %v4682
  call void @__niv_push(ptr %v4595, ptr %v4682, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4681:
  br label %endif4677
endif4677:
  %t4684 = load i64, ptr %v4642
  %t4685 = icmp eq i64 %t4684, 114
  br i1 %t4685, label %then4686, label %else4687
then4686:
  store ptr @.s161, ptr %v4688
  call void @__niv_push(ptr %v4595, ptr %v4688, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4687:
  br label %endif4683
endif4683:
  %t4690 = load i64, ptr %v4642
  %t4691 = icmp eq i64 %t4690, 98
  br i1 %t4691, label %then4692, label %else4693
then4692:
  %t4694 = trunc i64 8 to i32
  %t4695 = call ptr @nv_chr_str(i32 %t4694)
  store ptr %t4695, ptr %v4696
  call void @__niv_push(ptr %v4595, ptr %v4696, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4693:
  br label %endif4689
endif4689:
  %t4698 = load i64, ptr %v4642
  %t4699 = icmp eq i64 %t4698, 102
  br i1 %t4699, label %then4700, label %else4701
then4700:
  %t4702 = trunc i64 12 to i32
  %t4703 = call ptr @nv_chr_str(i32 %t4702)
  store ptr %t4703, ptr %v4704
  call void @__niv_push(ptr %v4595, ptr %v4704, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4701:
  br label %endif4697
endif4697:
  %t4706 = load i64, ptr %v4642
  %t4707 = icmp eq i64 %t4706, 34
  store i1 %t4707, ptr %v4708
  br i1 %t4707, label %done4710, label %rhs4709
rhs4709:
  %t4711 = load i64, ptr %v4642
  %t4712 = icmp eq i64 %t4711, 92
  store i1 %t4712, ptr %v4708
  br label %done4710
done4710:
  %t4713 = load i1, ptr %v4708
  store i1 %t4713, ptr %v4714
  br i1 %t4713, label %done4716, label %rhs4715
rhs4715:
  %t4717 = load i64, ptr %v4642
  %t4718 = icmp eq i64 %t4717, 47
  store i1 %t4718, ptr %v4714
  br label %done4716
done4716:
  %t4719 = load i1, ptr %v4714
  br i1 %t4719, label %then4720, label %else4721
then4720:
  %t4722 = load i64, ptr %v4642
  %t4723 = trunc i64 %t4722 to i32
  %t4724 = call ptr @nv_chr_str(i32 %t4723)
  store ptr %t4724, ptr %v4725
  call void @__niv_push(ptr %v4595, ptr %v4725, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4721:
  br label %endif4705
endif4705:
  %t4727 = load i64, ptr %v4642
  %t4728 = icmp eq i64 %t4727, 117
  br i1 %t4728, label %then4729, label %else4730
then4729:
  store i64 0, ptr %v4731
  store i64 0, ptr %v4732
  store i1 true, ptr %v4733
  %t4734 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4735 = load i64, ptr %t4734
  store i64 %t4735, ptr %v4736
  br label %head4737
head4737:
  %t4740 = load i64, ptr %v4736
  %t4741 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4742 = load i64, ptr %t4741
  %t4744 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4742, i64 4)
  %t4743 = extractvalue { i64, i1 } %t4744, 0
  %t4745 = extractvalue { i64, i1 } %t4744, 1
  br i1 %t4745, label %szbad4746, label %szok4747
szbad4746:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4747:
  %t4748 = icmp slt i64 %t4740, %t4743
  store i1 %t4748, ptr %v4749
  br i1 %t4748, label %rhs4750, label %done4751
rhs4750:
  %t4752 = load i64, ptr %v4736
  %t4753 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4754 = load %List, ptr %t4753
  %t4755 = extractvalue %List %t4754, 0
  %t4756 = icmp slt i64 %t4752, %t4755
  store i1 %t4756, ptr %v4749
  br label %done4751
done4751:
  %t4757 = load i1, ptr %v4749
  br i1 %t4757, label %body4738, label %done4739
body4738:
  %t4758 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4759 = load i64, ptr %v4736
  %t4760 = getelementptr %List, ptr %t4758, i32 0, i32 0
  %t4761 = load i64, ptr %t4760
  %t4762 = call i64 @__niv_idx(i64 %t4761, i64 %t4759, ptr @.s200)
  %t4763 = getelementptr %List, ptr %t4758, i32 0, i32 2
  %t4764 = load ptr, ptr %t4763
  %t4765 = getelementptr i32, ptr %t4764, i64 %t4762
  %t4766 = load i32, ptr %t4765
  %t4767 = zext i32 %t4766 to i64
  %t4768 = call i64 @"nv.jp_hex"(i64 %t4767)
  store i64 %t4768, ptr %v4769
  %t4771 = load i64, ptr %v4769
  %t4772 = icmp slt i64 %t4771, 0
  br i1 %t4772, label %then4773, label %else4774
then4773:
  store i1 false, ptr %v4733
  br label %endif4770
else4774:
  br label %endif4770
endif4770:
  %t4775 = load i64, ptr %v4731
  %t4777 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t4775, i64 16)
  %t4776 = extractvalue { i64, i1 } %t4777, 0
  %t4778 = extractvalue { i64, i1 } %t4777, 1
  br i1 %t4778, label %szbad4779, label %szok4780
szbad4779:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok4780:
  %t4781 = load i64, ptr %v4769
  %t4783 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4776, i64 %t4781)
  %t4782 = extractvalue { i64, i1 } %t4783, 0
  %t4784 = extractvalue { i64, i1 } %t4783, 1
  br i1 %t4784, label %szbad4785, label %szok4786
szbad4785:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4786:
  store i64 %t4782, ptr %v4731
  %t4787 = load i64, ptr %v4732
  %t4789 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4787, i64 1)
  %t4788 = extractvalue { i64, i1 } %t4789, 0
  %t4790 = extractvalue { i64, i1 } %t4789, 1
  br i1 %t4790, label %szbad4791, label %szok4792
szbad4791:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4792:
  store i64 %t4788, ptr %v4732
  %t4793 = load i64, ptr %v4736
  %t4795 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4793, i64 1)
  %t4794 = extractvalue { i64, i1 } %t4795, 0
  %t4796 = extractvalue { i64, i1 } %t4795, 1
  br i1 %t4796, label %szbad4797, label %szok4798
szbad4797:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4798:
  store i64 %t4794, ptr %v4736
  br label %head4737
done4739:
  %t4799 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4800 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4801 = load i64, ptr %t4800
  %t4803 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4801, i64 4)
  %t4802 = extractvalue { i64, i1 } %t4803, 0
  %t4804 = extractvalue { i64, i1 } %t4803, 1
  br i1 %t4804, label %szbad4805, label %szok4806
szbad4805:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4806:
  store i64 %t4802, ptr %t4799
  %t4808 = load i64, ptr %v4732
  %t4809 = icmp eq i64 %t4808, 0
  store i1 %t4809, ptr %v4810
  br i1 %t4809, label %done4812, label %rhs4811
rhs4811:
  %t4813 = load i1, ptr %v4733
  %t4814 = xor i1 %t4813, true
  store i1 %t4814, ptr %v4810
  br label %done4812
done4812:
  %t4815 = load i1, ptr %v4810
  store i1 %t4815, ptr %v4816
  br i1 %t4815, label %done4818, label %rhs4817
rhs4817:
  %t4819 = load i64, ptr %v4731
  %t4820 = icmp sge i64 %t4819, 55296
  store i1 %t4820, ptr %v4821
  br i1 %t4820, label %rhs4822, label %done4823
rhs4822:
  %t4824 = load i64, ptr %v4731
  %t4825 = icmp sle i64 %t4824, 57343
  store i1 %t4825, ptr %v4821
  br label %done4823
done4823:
  %t4826 = load i1, ptr %v4821
  store i1 %t4826, ptr %v4816
  br label %done4818
done4818:
  %t4827 = load i1, ptr %v4816
  br i1 %t4827, label %then4828, label %else4829
then4828:
  %t4830 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4831 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4832 = load i64, ptr %t4831
  %t4834 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4832, i64 1)
  %t4833 = extractvalue { i64, i1 } %t4834, 0
  %t4835 = extractvalue { i64, i1 } %t4834, 1
  br i1 %t4835, label %szbad4836, label %szok4837
szbad4836:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4837:
  store i64 %t4833, ptr %t4830
  %t4838 = call ptr @"nv.j_bs"()
  %t4839 = call ptr @__niv_cat(ptr @.s206, ptr %t4838)
  %t4840 = call ptr @__niv_cat(ptr %t4839, ptr @.s207)
  call void @"nv.jp_fail"(ptr %a0, ptr %t4840)
  ret ptr @.s2
else4829:
  br label %endif4807
endif4807:
  %t4841 = load i64, ptr %v4731
  %t4842 = trunc i64 %t4841 to i32
  %t4843 = call ptr @nv_chr_str(i32 %t4842)
  store ptr %t4843, ptr %v4844
  call void @__niv_push(ptr %v4595, ptr %v4844, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %head4596
else4730:
  br label %endif4726
endif4726:
  %t4845 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4846 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4847 = load i64, ptr %t4846
  %t4849 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4847, i64 1)
  %t4848 = extractvalue { i64, i1 } %t4849, 0
  %t4850 = extractvalue { i64, i1 } %t4849, 1
  br i1 %t4850, label %szbad4851, label %szok4852
szbad4851:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok4852:
  store i64 %t4848, ptr %t4845
  %t4853 = call ptr @"nv.j_bs"()
  %t4854 = call ptr @__niv_cat(ptr @.s206, ptr %t4853)
  %t4855 = call ptr @__niv_cat(ptr %t4854, ptr @.s208)
  call void @"nv.jp_fail"(ptr %a0, ptr %t4855)
  ret ptr @.s2
done4598:
  %t4856 = call ptr @"nv.j_dq"()
  %t4857 = call ptr @__niv_cat(ptr @.s209, ptr %t4856)
  call void @"nv.jp_fail"(ptr %a0, ptr %t4857)
  ret ptr @.s2
}
define %"S.Json" @"nv.jp_value"(ptr %a0, i64 %a1) {
entry:
  %v4858 = alloca i64
  %v4878 = alloca i64
  %v4892 = alloca %List
  %v4893 = alloca %List
  %v4934 = alloca ptr
  %v4966 = alloca %"S.Json"
  %v4976 = alloca ptr
  %v4978 = alloca %"S.Json"
  %v5033 = alloca %List
  %v5072 = alloca %"S.Json"
  %v5114 = alloca ptr
  %v5164 = alloca i1
  %v5169 = alloca i1
  %v5180 = alloca i64
  %v5201 = alloca i64
  %v5205 = alloca i1
  %v5211 = alloca i1
  %v5217 = alloca i1
  %v5223 = alloca i1
  %v5229 = alloca i1
  %v5235 = alloca i1
  %v5251 = alloca %List
  %v5255 = alloca i64
  %v5256 = alloca i64
  %v5274 = alloca ptr
  %v5279 = alloca ptr
  %v5281 = alloca { i8, i64, ptr }
  %v5283 = alloca { i8, i64, ptr }
  %v5301 = alloca { i8, double, ptr }
  %v5303 = alloca { i8, double, ptr }
  store i64 %a1, ptr %v4858
  br label %start
start:
  %t4860 = load i64, ptr %v4858
  %t4861 = icmp sgt i64 %t4860, 200
  br i1 %t4861, label %then4862, label %else4863
then4862:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s210)
  %t4864 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4864
else4863:
  br label %endif4859
endif4859:
  call void @"nv.jp_ws"(ptr %a0)
  %t4866 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4867 = load i64, ptr %t4866
  %t4868 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t4869 = load %List, ptr %t4868
  %t4870 = extractvalue %List %t4869, 0
  %t4871 = icmp sge i64 %t4867, %t4870
  br i1 %t4871, label %then4872, label %else4873
then4872:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s211)
  %t4874 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4874
else4873:
  br label %endif4865
endif4865:
  %t4875 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4876 = load i64, ptr %t4875
  %t4877 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4876)
  store i64 %t4877, ptr %v4878
  %t4880 = load i64, ptr %v4878
  %t4881 = icmp eq i64 %t4880, 123
  br i1 %t4881, label %then4882, label %else4883
then4882:
  %t4884 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4885 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4886 = load i64, ptr %t4885
  %t4888 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4886, i64 1)
  %t4887 = extractvalue { i64, i1 } %t4888, 0
  %t4889 = extractvalue { i64, i1 } %t4888, 1
  br i1 %t4889, label %szbad4890, label %szok4891
szbad4890:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4891:
  store i64 %t4887, ptr %t4884
  store %List zeroinitializer, ptr %v4892
  store %List zeroinitializer, ptr %v4893
  call void @"nv.jp_ws"(ptr %a0)
  %t4895 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4896 = load i64, ptr %t4895
  %t4897 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4896)
  %t4898 = icmp eq i64 %t4897, 125
  br i1 %t4898, label %then4899, label %else4900
then4899:
  %t4901 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4902 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4903 = load i64, ptr %t4902
  %t4905 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4903, i64 1)
  %t4904 = extractvalue { i64, i1 } %t4905, 0
  %t4906 = extractvalue { i64, i1 } %t4905, 1
  br i1 %t4906, label %szbad4907, label %szok4908
szbad4907:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4908:
  store i64 %t4904, ptr %t4901
  %t4909 = insertvalue %"S.Json" undef, i32 6, 0
  %t4910 = load %List, ptr %v4892
  %t4911 = call %List @"clone.List_of_String"(%List %t4910)
  %t4912 = insertvalue %"S.Json" %t4909, %List %t4911, 6
  %t4913 = load %List, ptr %v4893
  %t4914 = call %List @"clone.List_of_Json"(%List %t4913)
  %t4915 = insertvalue %"S.Json" %t4912, %List %t4914, 7
  ret %"S.Json" %t4915
else4900:
  br label %endif4894
endif4894:
  br label %head4916
head4916:
  br i1 true, label %body4917, label %done4918
body4917:
  call void @"nv.jp_ws"(ptr %a0)
  %t4920 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4921 = load i64, ptr %t4920
  %t4922 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4921)
  %t4923 = icmp ne i64 %t4922, 34
  br i1 %t4923, label %then4924, label %else4925
then4924:
  %t4926 = call ptr @"nv.j_dq"()
  %t4927 = call ptr @__niv_cat(ptr @.s212, ptr %t4926)
  %t4928 = call ptr @__niv_cat(ptr %t4927, ptr @.s213)
  %t4929 = call ptr @"nv.j_dq"()
  %t4930 = call ptr @__niv_cat(ptr %t4928, ptr %t4929)
  %t4931 = call ptr @__niv_cat(ptr %t4930, ptr @.s214)
  call void @"nv.jp_fail"(ptr %a0, ptr %t4931)
  %t4932 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4932
else4925:
  br label %endif4919
endif4919:
  %t4933 = call ptr @"nv.jp_string"(ptr %a0)
  store ptr %t4933, ptr %v4934
  %t4936 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t4937 = load ptr, ptr %t4936
  %t4939 = call i32 @strcmp(ptr %t4937, ptr @.s2)
  %t4938 = icmp ne i32 %t4939, 0
  br i1 %t4938, label %then4940, label %else4941
then4940:
  %t4942 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4942
else4941:
  br label %endif4935
endif4935:
  call void @"nv.jp_ws"(ptr %a0)
  %t4944 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4945 = load i64, ptr %t4944
  %t4946 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4945)
  %t4947 = icmp ne i64 %t4946, 58
  br i1 %t4947, label %then4948, label %else4949
then4948:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s215)
  %t4950 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4950
else4949:
  br label %endif4943
endif4943:
  %t4951 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4952 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4953 = load i64, ptr %t4952
  %t4955 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4953, i64 1)
  %t4954 = extractvalue { i64, i1 } %t4955, 0
  %t4956 = extractvalue { i64, i1 } %t4955, 1
  br i1 %t4956, label %szbad4957, label %szok4958
szbad4957:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4958:
  store i64 %t4954, ptr %t4951
  %t4959 = load i64, ptr %v4858
  %t4961 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4959, i64 1)
  %t4960 = extractvalue { i64, i1 } %t4961, 0
  %t4962 = extractvalue { i64, i1 } %t4961, 1
  br i1 %t4962, label %szbad4963, label %szok4964
szbad4963:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4964:
  %t4965 = call %"S.Json" @"nv.jp_value"(ptr %a0, i64 %t4960)
  store %"S.Json" %t4965, ptr %v4966
  %t4968 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t4969 = load ptr, ptr %t4968
  %t4971 = call i32 @strcmp(ptr %t4969, ptr @.s2)
  %t4970 = icmp ne i32 %t4971, 0
  br i1 %t4970, label %then4972, label %else4973
then4972:
  %t4974 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t4974
else4973:
  br label %endif4967
endif4967:
  %t4975 = load ptr, ptr %v4934
  store ptr %t4975, ptr %v4976
  call void @__niv_push(ptr %v4892, ptr %v4976, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t4977 = load %"S.Json", ptr %v4966
  store %"S.Json" %t4977, ptr %v4978
  call void @__niv_push(ptr %v4893, ptr %v4978, i64 ptrtoint (ptr getelementptr (%"S.Json", ptr null, i32 1) to i64))
  call void @"nv.jp_ws"(ptr %a0)
  %t4980 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4981 = load i64, ptr %t4980
  %t4982 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4981)
  %t4983 = icmp eq i64 %t4982, 44
  br i1 %t4983, label %then4984, label %else4985
then4984:
  %t4986 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4987 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4988 = load i64, ptr %t4987
  %t4990 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t4988, i64 1)
  %t4989 = extractvalue { i64, i1 } %t4990, 0
  %t4991 = extractvalue { i64, i1 } %t4990, 1
  br i1 %t4991, label %szbad4992, label %szok4993
szbad4992:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok4993:
  store i64 %t4989, ptr %t4986
  br label %head4916
else4985:
  br label %endif4979
endif4979:
  %t4995 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t4996 = load i64, ptr %t4995
  %t4997 = call i64 @"nv.jp_at"(ptr %a0, i64 %t4996)
  %t4998 = icmp eq i64 %t4997, 125
  br i1 %t4998, label %then4999, label %else5000
then4999:
  %t5001 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5002 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5003 = load i64, ptr %t5002
  %t5005 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5003, i64 1)
  %t5004 = extractvalue { i64, i1 } %t5005, 0
  %t5006 = extractvalue { i64, i1 } %t5005, 1
  br i1 %t5006, label %szbad5007, label %szok5008
szbad5007:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5008:
  store i64 %t5004, ptr %t5001
  %t5009 = insertvalue %"S.Json" undef, i32 6, 0
  %t5010 = load %List, ptr %v4892
  %t5011 = call %List @"clone.List_of_String"(%List %t5010)
  %t5012 = insertvalue %"S.Json" %t5009, %List %t5011, 6
  %t5013 = load %List, ptr %v4893
  %t5014 = call %List @"clone.List_of_Json"(%List %t5013)
  %t5015 = insertvalue %"S.Json" %t5012, %List %t5014, 7
  ret %"S.Json" %t5015
else5000:
  br label %endif4994
endif4994:
  %t5016 = call ptr @"nv.j_rb"()
  %t5017 = call ptr @__niv_cat(ptr @.s216, ptr %t5016)
  %t5018 = call ptr @__niv_cat(ptr %t5017, ptr @.s217)
  call void @"nv.jp_fail"(ptr %a0, ptr %t5018)
  %t5019 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5019
done4918:
  br label %endif4879
else4883:
  br label %endif4879
endif4879:
  %t5021 = load i64, ptr %v4878
  %t5022 = icmp eq i64 %t5021, 91
  br i1 %t5022, label %then5023, label %else5024
then5023:
  %t5025 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5026 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5027 = load i64, ptr %t5026
  %t5029 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5027, i64 1)
  %t5028 = extractvalue { i64, i1 } %t5029, 0
  %t5030 = extractvalue { i64, i1 } %t5029, 1
  br i1 %t5030, label %szbad5031, label %szok5032
szbad5031:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5032:
  store i64 %t5028, ptr %t5025
  store %List zeroinitializer, ptr %v5033
  call void @"nv.jp_ws"(ptr %a0)
  %t5035 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5036 = load i64, ptr %t5035
  %t5037 = call i64 @"nv.jp_at"(ptr %a0, i64 %t5036)
  %t5038 = icmp eq i64 %t5037, 93
  br i1 %t5038, label %then5039, label %else5040
then5039:
  %t5041 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5042 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5043 = load i64, ptr %t5042
  %t5045 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5043, i64 1)
  %t5044 = extractvalue { i64, i1 } %t5045, 0
  %t5046 = extractvalue { i64, i1 } %t5045, 1
  br i1 %t5046, label %szbad5047, label %szok5048
szbad5047:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5048:
  store i64 %t5044, ptr %t5041
  %t5049 = insertvalue %"S.Json" undef, i32 5, 0
  %t5050 = load %List, ptr %v5033
  %t5051 = call %List @"clone.List_of_Json"(%List %t5050)
  %t5052 = insertvalue %"S.Json" %t5049, %List %t5051, 5
  ret %"S.Json" %t5052
else5040:
  br label %endif5034
endif5034:
  br label %head5053
head5053:
  br i1 true, label %body5054, label %done5055
body5054:
  %t5056 = load i64, ptr %v4858
  %t5058 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5056, i64 1)
  %t5057 = extractvalue { i64, i1 } %t5058, 0
  %t5059 = extractvalue { i64, i1 } %t5058, 1
  br i1 %t5059, label %szbad5060, label %szok5061
szbad5060:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5061:
  %t5062 = call %"S.Json" @"nv.jp_value"(ptr %a0, i64 %t5057)
  store %"S.Json" %t5062, ptr %v4966
  %t5064 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t5065 = load ptr, ptr %t5064
  %t5067 = call i32 @strcmp(ptr %t5065, ptr @.s2)
  %t5066 = icmp ne i32 %t5067, 0
  br i1 %t5066, label %then5068, label %else5069
then5068:
  %t5070 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5070
else5069:
  br label %endif5063
endif5063:
  %t5071 = load %"S.Json", ptr %v4966
  store %"S.Json" %t5071, ptr %v5072
  call void @__niv_push(ptr %v5033, ptr %v5072, i64 ptrtoint (ptr getelementptr (%"S.Json", ptr null, i32 1) to i64))
  call void @"nv.jp_ws"(ptr %a0)
  %t5074 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5075 = load i64, ptr %t5074
  %t5076 = call i64 @"nv.jp_at"(ptr %a0, i64 %t5075)
  %t5077 = icmp eq i64 %t5076, 44
  br i1 %t5077, label %then5078, label %else5079
then5078:
  %t5080 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5081 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5082 = load i64, ptr %t5081
  %t5084 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5082, i64 1)
  %t5083 = extractvalue { i64, i1 } %t5084, 0
  %t5085 = extractvalue { i64, i1 } %t5084, 1
  br i1 %t5085, label %szbad5086, label %szok5087
szbad5086:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5087:
  store i64 %t5083, ptr %t5080
  br label %head5053
else5079:
  br label %endif5073
endif5073:
  %t5089 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5090 = load i64, ptr %t5089
  %t5091 = call i64 @"nv.jp_at"(ptr %a0, i64 %t5090)
  %t5092 = icmp eq i64 %t5091, 93
  br i1 %t5092, label %then5093, label %else5094
then5093:
  %t5095 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5096 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5097 = load i64, ptr %t5096
  %t5099 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5097, i64 1)
  %t5098 = extractvalue { i64, i1 } %t5099, 0
  %t5100 = extractvalue { i64, i1 } %t5099, 1
  br i1 %t5100, label %szbad5101, label %szok5102
szbad5101:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5102:
  store i64 %t5098, ptr %t5095
  %t5103 = insertvalue %"S.Json" undef, i32 5, 0
  %t5104 = load %List, ptr %v5033
  %t5105 = call %List @"clone.List_of_Json"(%List %t5104)
  %t5106 = insertvalue %"S.Json" %t5103, %List %t5105, 5
  ret %"S.Json" %t5106
else5094:
  br label %endif5088
endif5088:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s218)
  %t5107 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5107
done5055:
  br label %endif5020
else5024:
  br label %endif5020
endif5020:
  %t5109 = load i64, ptr %v4878
  %t5110 = icmp eq i64 %t5109, 34
  br i1 %t5110, label %then5111, label %else5112
then5111:
  %t5113 = call ptr @"nv.jp_string"(ptr %a0)
  store ptr %t5113, ptr %v5114
  %t5116 = getelementptr %"S.JP", ptr %a0, i32 0, i32 2
  %t5117 = load ptr, ptr %t5116
  %t5119 = call i32 @strcmp(ptr %t5117, ptr @.s2)
  %t5118 = icmp ne i32 %t5119, 0
  br i1 %t5118, label %then5120, label %else5121
then5120:
  %t5122 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5122
else5121:
  br label %endif5115
endif5115:
  %t5123 = insertvalue %"S.Json" undef, i32 4, 0
  %t5124 = load ptr, ptr %v5114
  %t5125 = insertvalue %"S.Json" %t5123, ptr %t5124, 4
  ret %"S.Json" %t5125
else5112:
  br label %endif5108
endif5108:
  %t5127 = load i64, ptr %v4878
  %t5128 = icmp eq i64 %t5127, 116
  br i1 %t5128, label %then5129, label %else5130
then5129:
  %t5132 = call i1 @"nv.jp_word"(ptr %a0, ptr @.s167)
  br i1 %t5132, label %then5133, label %else5134
then5133:
  %t5135 = insertvalue %"S.Json" undef, i32 1, 0
  %t5136 = insertvalue %"S.Json" %t5135, i1 true, 1
  ret %"S.Json" %t5136
else5134:
  br label %endif5131
endif5131:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s219)
  %t5137 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5137
else5130:
  br label %endif5126
endif5126:
  %t5139 = load i64, ptr %v4878
  %t5140 = icmp eq i64 %t5139, 102
  br i1 %t5140, label %then5141, label %else5142
then5141:
  %t5144 = call i1 @"nv.jp_word"(ptr %a0, ptr @.s172)
  br i1 %t5144, label %then5145, label %else5146
then5145:
  %t5147 = insertvalue %"S.Json" undef, i32 1, 0
  %t5148 = insertvalue %"S.Json" %t5147, i1 false, 1
  ret %"S.Json" %t5148
else5146:
  br label %endif5143
endif5143:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s219)
  %t5149 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5149
else5142:
  br label %endif5138
endif5138:
  %t5151 = load i64, ptr %v4878
  %t5152 = icmp eq i64 %t5151, 110
  br i1 %t5152, label %then5153, label %else5154
then5153:
  %t5156 = call i1 @"nv.jp_word"(ptr %a0, ptr @.s192)
  br i1 %t5156, label %then5157, label %else5158
then5157:
  %t5159 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5159
else5158:
  br label %endif5155
endif5155:
  call void @"nv.jp_fail"(ptr %a0, ptr @.s219)
  %t5160 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5160
else5154:
  br label %endif5150
endif5150:
  %t5162 = load i64, ptr %v4878
  %t5163 = icmp eq i64 %t5162, 45
  store i1 %t5163, ptr %v5164
  br i1 %t5163, label %done5166, label %rhs5165
rhs5165:
  %t5167 = load i64, ptr %v4878
  %t5168 = icmp sge i64 %t5167, 48
  store i1 %t5168, ptr %v5169
  br i1 %t5168, label %rhs5170, label %done5171
rhs5170:
  %t5172 = load i64, ptr %v4878
  %t5173 = icmp sle i64 %t5172, 57
  store i1 %t5173, ptr %v5169
  br label %done5171
done5171:
  %t5174 = load i1, ptr %v5169
  store i1 %t5174, ptr %v5164
  br label %done5166
done5166:
  %t5175 = load i1, ptr %v5164
  br i1 %t5175, label %then5176, label %else5177
then5176:
  %t5178 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5179 = load i64, ptr %t5178
  store i64 %t5179, ptr %v5180
  %t5181 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5182 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5183 = load i64, ptr %t5182
  %t5185 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5183, i64 1)
  %t5184 = extractvalue { i64, i1 } %t5185, 0
  %t5186 = extractvalue { i64, i1 } %t5185, 1
  br i1 %t5186, label %szbad5187, label %szok5188
szbad5187:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5188:
  store i64 %t5184, ptr %t5181
  br label %head5189
head5189:
  %t5192 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5193 = load i64, ptr %t5192
  %t5194 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t5195 = load %List, ptr %t5194
  %t5196 = extractvalue %List %t5195, 0
  %t5197 = icmp slt i64 %t5193, %t5196
  br i1 %t5197, label %body5190, label %done5191
body5190:
  %t5198 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5199 = load i64, ptr %t5198
  %t5200 = call i64 @"nv.jp_at"(ptr %a0, i64 %t5199)
  store i64 %t5200, ptr %v5201
  %t5203 = load i64, ptr %v5201
  %t5204 = icmp sge i64 %t5203, 48
  store i1 %t5204, ptr %v5205
  br i1 %t5204, label %rhs5206, label %done5207
rhs5206:
  %t5208 = load i64, ptr %v5201
  %t5209 = icmp sle i64 %t5208, 57
  store i1 %t5209, ptr %v5205
  br label %done5207
done5207:
  %t5210 = load i1, ptr %v5205
  store i1 %t5210, ptr %v5211
  br i1 %t5210, label %done5213, label %rhs5212
rhs5212:
  %t5214 = load i64, ptr %v5201
  %t5215 = icmp eq i64 %t5214, 46
  store i1 %t5215, ptr %v5211
  br label %done5213
done5213:
  %t5216 = load i1, ptr %v5211
  store i1 %t5216, ptr %v5217
  br i1 %t5216, label %done5219, label %rhs5218
rhs5218:
  %t5220 = load i64, ptr %v5201
  %t5221 = icmp eq i64 %t5220, 101
  store i1 %t5221, ptr %v5217
  br label %done5219
done5219:
  %t5222 = load i1, ptr %v5217
  store i1 %t5222, ptr %v5223
  br i1 %t5222, label %done5225, label %rhs5224
rhs5224:
  %t5226 = load i64, ptr %v5201
  %t5227 = icmp eq i64 %t5226, 69
  store i1 %t5227, ptr %v5223
  br label %done5225
done5225:
  %t5228 = load i1, ptr %v5223
  store i1 %t5228, ptr %v5229
  br i1 %t5228, label %done5231, label %rhs5230
rhs5230:
  %t5232 = load i64, ptr %v5201
  %t5233 = icmp eq i64 %t5232, 43
  store i1 %t5233, ptr %v5229
  br label %done5231
done5231:
  %t5234 = load i1, ptr %v5229
  store i1 %t5234, ptr %v5235
  br i1 %t5234, label %done5237, label %rhs5236
rhs5236:
  %t5238 = load i64, ptr %v5201
  %t5239 = icmp eq i64 %t5238, 45
  store i1 %t5239, ptr %v5235
  br label %done5237
done5237:
  %t5240 = load i1, ptr %v5235
  br i1 %t5240, label %then5241, label %else5242
then5241:
  %t5243 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5244 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5245 = load i64, ptr %t5244
  %t5247 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5245, i64 1)
  %t5246 = extractvalue { i64, i1 } %t5247, 0
  %t5248 = extractvalue { i64, i1 } %t5247, 1
  br i1 %t5248, label %szbad5249, label %szok5250
szbad5249:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5250:
  store i64 %t5246, ptr %t5243
  br label %endif5202
else5242:
  br label %done5191
endif5202:
  br label %head5189
done5191:
  store %List zeroinitializer, ptr %v5251
  %t5252 = load i64, ptr %v5180
  %t5253 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5254 = load i64, ptr %t5253
  store i64 %t5252, ptr %v5255
  store i64 %t5254, ptr %v5256
  br label %chead5257
chead5257:
  %t5261 = load i64, ptr %v5255
  %t5262 = load i64, ptr %v5256
  %t5263 = icmp slt i64 %t5261, %t5262
  br i1 %t5263, label %cbody5258, label %cdone5260
cbody5258:
  %t5264 = getelementptr %"S.JP", ptr %a0, i32 0, i32 0
  %t5265 = load i64, ptr %v5255
  %t5266 = getelementptr %List, ptr %t5264, i32 0, i32 0
  %t5267 = load i64, ptr %t5266
  %t5268 = call i64 @__niv_idx(i64 %t5267, i64 %t5265, ptr @.s200)
  %t5269 = getelementptr %List, ptr %t5264, i32 0, i32 2
  %t5270 = load ptr, ptr %t5269
  %t5271 = getelementptr i32, ptr %t5270, i64 %t5268
  %t5272 = load i32, ptr %t5271
  %t5273 = call ptr @nv_chr_str(i32 %t5272)
  store ptr %t5273, ptr %v5274
  call void @__niv_push(ptr %v5251, ptr %v5274, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep5259
cstep5259:
  %t5275 = load i64, ptr %v5255
  %t5276 = add i64 %t5275, 1
  store i64 %t5276, ptr %v5255
  br label %chead5257
cdone5260:
  %t5277 = load %List, ptr %v5251
  %t5278 = call ptr @"join.String"(%List %t5277, ptr @.s2)
  store ptr %t5278, ptr %v5279
  %t5280 = load ptr, ptr %v5279
  call void @nv_parse_int(ptr %v5281, ptr %t5280)
  %t5282 = load { i8, i64, ptr }, ptr %v5281
  store { i8, i64, ptr } %t5282, ptr %v5283
  %t5285 = load { i8, i64, ptr }, ptr %v5283
  %t5286 = extractvalue { i8, i64, ptr } %t5285, 0
  %t5287 = icmp ne i8 %t5286, 0
  br i1 %t5287, label %then5288, label %else5289
then5288:
  %t5290 = insertvalue %"S.Json" undef, i32 2, 0
  %t5291 = load { i8, i64, ptr }, ptr %v5283
  %t5292 = extractvalue { i8, i64, ptr } %t5291, 0
  %t5293 = icmp ne i8 %t5292, 0
  br i1 %t5293, label %unwok5294, label %unwbad5295
unwbad5295:
  %t5296 = extractvalue { i8, i64, ptr } %t5291, 2
  %t5297 = call ptr @__niv_cat(ptr @.s61, ptr %t5296)
  call void @__niv_crash(ptr %t5297)
  unreachable
unwok5294:
  %t5298 = extractvalue { i8, i64, ptr } %t5291, 1
  %t5299 = insertvalue %"S.Json" %t5290, i64 %t5298, 2
  ret %"S.Json" %t5299
else5289:
  br label %endif5284
endif5284:
  %t5300 = load ptr, ptr %v5279
  call void @nv_parse_float(ptr %v5301, ptr %t5300)
  %t5302 = load { i8, double, ptr }, ptr %v5301
  store { i8, double, ptr } %t5302, ptr %v5303
  %t5305 = load { i8, double, ptr }, ptr %v5303
  %t5306 = extractvalue { i8, double, ptr } %t5305, 0
  %t5307 = icmp ne i8 %t5306, 0
  br i1 %t5307, label %then5308, label %else5309
then5308:
  %t5310 = insertvalue %"S.Json" undef, i32 3, 0
  %t5311 = load { i8, double, ptr }, ptr %v5303
  %t5312 = extractvalue { i8, double, ptr } %t5311, 0
  %t5313 = icmp ne i8 %t5312, 0
  br i1 %t5313, label %unwok5314, label %unwbad5315
unwbad5315:
  %t5316 = extractvalue { i8, double, ptr } %t5311, 2
  %t5317 = call ptr @__niv_cat(ptr @.s61, ptr %t5316)
  call void @__niv_crash(ptr %t5317)
  unreachable
unwok5314:
  %t5318 = extractvalue { i8, double, ptr } %t5311, 1
  %t5319 = insertvalue %"S.Json" %t5310, double %t5318, 3
  ret %"S.Json" %t5319
else5309:
  br label %endif5304
endif5304:
  %t5320 = getelementptr %"S.JP", ptr %a0, i32 0, i32 1
  %t5321 = load i64, ptr %v5180
  store i64 %t5321, ptr %t5320
  call void @"nv.jp_fail"(ptr %a0, ptr @.s220)
  %t5322 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5322
else5177:
  br label %endif5161
endif5161:
  %t5323 = call ptr @"nv.j_dq"()
  %t5324 = call ptr @__niv_cat(ptr @.s221, ptr %t5323)
  %t5325 = call ptr @__niv_cat(ptr %t5324, ptr @.s222)
  %t5326 = call ptr @"nv.j_dq"()
  %t5327 = call ptr @__niv_cat(ptr %t5325, ptr %t5326)
  %t5328 = call ptr @__niv_cat(ptr %t5327, ptr @.s223)
  call void @"nv.jp_fail"(ptr %a0, ptr %t5328)
  %t5329 = insertvalue %"S.Json" undef, i32 0, 0
  ret %"S.Json" %t5329
}
define { i8, %"S.Json", ptr } @"nv.json_parse"(ptr %a0) {
entry:
  %v5330 = alloca ptr
  %v5332 = alloca %List
  %v5337 = alloca %"S.JP"
  %v5339 = alloca %"S.Json"
  store ptr %a0, ptr %v5330
  br label %start
start:
  %t5331 = load ptr, ptr %v5330
  call void @nv_chars(ptr %v5332, ptr %t5331)
  %t5333 = load %List, ptr %v5332
  %t5334 = insertvalue %"S.JP" undef, %List %t5333, 0
  %t5335 = insertvalue %"S.JP" %t5334, i64 0, 1
  %t5336 = insertvalue %"S.JP" %t5335, ptr @.s2, 2
  store %"S.JP" %t5336, ptr %v5337
  %t5338 = call %"S.Json" @"nv.jp_value"(ptr %v5337, i64 0)
  store %"S.Json" %t5338, ptr %v5339
  %t5341 = getelementptr %"S.JP", ptr %v5337, i32 0, i32 2
  %t5342 = load ptr, ptr %t5341
  %t5344 = call i32 @strcmp(ptr %t5342, ptr @.s2)
  %t5343 = icmp ne i32 %t5344, 0
  br i1 %t5343, label %then5345, label %else5346
then5345:
  %t5347 = getelementptr %"S.JP", ptr %v5337, i32 0, i32 2
  %t5348 = load ptr, ptr %t5347
  %t5349 = insertvalue %"S.Json" undef, i32 0, 0
  %t5350 = insertvalue { i8, %"S.Json", ptr } undef, i8 0, 0
  %t5351 = insertvalue { i8, %"S.Json", ptr } %t5350, %"S.Json" %t5349, 1
  %t5352 = insertvalue { i8, %"S.Json", ptr } %t5351, ptr %t5348, 2
  ret { i8, %"S.Json", ptr } %t5352
else5346:
  br label %endif5340
endif5340:
  call void @"nv.jp_ws"(ptr %v5337)
  %t5354 = getelementptr %"S.JP", ptr %v5337, i32 0, i32 1
  %t5355 = load i64, ptr %t5354
  %t5356 = getelementptr %"S.JP", ptr %v5337, i32 0, i32 0
  %t5357 = load %List, ptr %t5356
  %t5358 = extractvalue %List %t5357, 0
  %t5359 = icmp slt i64 %t5355, %t5358
  br i1 %t5359, label %then5360, label %else5361
then5360:
  call void @"nv.jp_fail"(ptr %v5337, ptr @.s224)
  %t5362 = getelementptr %"S.JP", ptr %v5337, i32 0, i32 2
  %t5363 = load ptr, ptr %t5362
  %t5364 = insertvalue %"S.Json" undef, i32 0, 0
  %t5365 = insertvalue { i8, %"S.Json", ptr } undef, i8 0, 0
  %t5366 = insertvalue { i8, %"S.Json", ptr } %t5365, %"S.Json" %t5364, 1
  %t5367 = insertvalue { i8, %"S.Json", ptr } %t5366, ptr %t5363, 2
  ret { i8, %"S.Json", ptr } %t5367
else5361:
  br label %endif5353
endif5353:
  %t5368 = load %"S.Json", ptr %v5339
  %t5369 = insertvalue { i8, %"S.Json", ptr } undef, i8 1, 0
  %t5370 = insertvalue { i8, %"S.Json", ptr } %t5369, %"S.Json" %t5368, 1
  %t5371 = insertvalue { i8, %"S.Json", ptr } %t5370, ptr null, 2
  ret { i8, %"S.Json", ptr } %t5371
}
define { i8, %"S.Json" } @"nv.json_get"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5372 = alloca %"S.Json"
  %v5373 = alloca ptr
  %v5382 = alloca %List
  %v5384 = alloca %List
  %v5388 = alloca i64
  %v5389 = alloca i64
  store %"S.Json" %a0, ptr %v5372
  store ptr %a1, ptr %v5373
  br label %start
start:
  %t5374 = load %"S.Json", ptr %v5372
  %t5378 = extractvalue %"S.Json" %t5374, 0
  %t5379 = icmp eq i32 %t5378, 6
  %t5380 = extractvalue %"S.Json" %t5374, 6
  %t5381 = extractvalue %"S.Json" %t5374, 7
  br i1 %t5379, label %mbody5376, label %mnext5377
mbody5376:
  %t5383 = call %List @"clone.List_of_String"(%List %t5380)
  store %List %t5383, ptr %v5382
  %t5385 = call %List @"clone.List_of_Json"(%List %t5381)
  store %List %t5385, ptr %v5384
  %t5386 = load %List, ptr %v5382
  %t5387 = extractvalue %List %t5386, 0
  store i64 0, ptr %v5388
  store i64 %t5387, ptr %v5389
  br label %chead5390
chead5390:
  %t5394 = load i64, ptr %v5388
  %t5395 = load i64, ptr %v5389
  %t5396 = icmp slt i64 %t5394, %t5395
  br i1 %t5396, label %cbody5391, label %cdone5393
cbody5391:
  %t5398 = load i64, ptr %v5388
  %t5399 = getelementptr %List, ptr %v5382, i32 0, i32 0
  %t5400 = load i64, ptr %t5399
  %t5401 = call i64 @__niv_idx(i64 %t5400, i64 %t5398, ptr @.s198)
  %t5402 = getelementptr %List, ptr %v5382, i32 0, i32 2
  %t5403 = load ptr, ptr %t5402
  %t5404 = getelementptr ptr, ptr %t5403, i64 %t5401
  %t5405 = load ptr, ptr %t5404
  %t5406 = load ptr, ptr %v5373
  %t5408 = call i32 @strcmp(ptr %t5405, ptr %t5406)
  %t5407 = icmp eq i32 %t5408, 0
  br i1 %t5407, label %then5409, label %else5410
then5409:
  %t5411 = load i64, ptr %v5388
  %t5412 = getelementptr %List, ptr %v5384, i32 0, i32 0
  %t5413 = load i64, ptr %t5412
  %t5414 = call i64 @__niv_idx(i64 %t5413, i64 %t5411, ptr @.s199)
  %t5415 = getelementptr %List, ptr %v5384, i32 0, i32 2
  %t5416 = load ptr, ptr %t5415
  %t5417 = getelementptr %"S.Json", ptr %t5416, i64 %t5414
  %t5418 = load %"S.Json", ptr %t5417
  %t5419 = insertvalue { i8, %"S.Json" } undef, i8 1, 0
  %t5420 = insertvalue { i8, %"S.Json" } %t5419, %"S.Json" %t5418, 1
  ret { i8, %"S.Json" } %t5420
else5410:
  br label %endif5397
endif5397:
  br label %cstep5392
cstep5392:
  %t5421 = load i64, ptr %v5388
  %t5422 = add i64 %t5421, 1
  store i64 %t5422, ptr %v5388
  br label %chead5390
cdone5393:
  br label %mend5375
mnext5377:
  br label %mend5375
mend5375:
  %t5423 = insertvalue %"S.Json" undef, i32 0, 0
  %t5424 = insertvalue { i8, %"S.Json" } undef, i8 0, 0
  %t5425 = insertvalue { i8, %"S.Json" } %t5424, %"S.Json" %t5423, 1
  ret { i8, %"S.Json" } %t5425
}
define { i8, %"S.Json" } @"nv.json_at"(%"S.Json" %a0, i64 %a1) {
entry:
  %v5426 = alloca %"S.Json"
  %v5427 = alloca i64
  %v5435 = alloca %List
  %v5439 = alloca i64
  %v5441 = alloca i64
  %v5457 = alloca i1
  store %"S.Json" %a0, ptr %v5426
  store i64 %a1, ptr %v5427
  br label %start
start:
  %t5428 = load %"S.Json", ptr %v5426
  %t5432 = extractvalue %"S.Json" %t5428, 0
  %t5433 = icmp eq i32 %t5432, 5
  %t5434 = extractvalue %"S.Json" %t5428, 5
  br i1 %t5433, label %mbody5430, label %mnext5431
mbody5430:
  %t5436 = call %List @"clone.List_of_Json"(%List %t5434)
  store %List %t5436, ptr %v5435
  %t5437 = load %List, ptr %v5435
  %t5438 = extractvalue %List %t5437, 0
  store i64 %t5438, ptr %v5439
  %t5440 = load i64, ptr %v5427
  store i64 %t5440, ptr %v5441
  %t5443 = load i64, ptr %v5427
  %t5444 = icmp slt i64 %t5443, 0
  br i1 %t5444, label %then5445, label %else5446
then5445:
  %t5447 = load i64, ptr %v5427
  %t5448 = load i64, ptr %v5439
  %t5450 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5447, i64 %t5448)
  %t5449 = extractvalue { i64, i1 } %t5450, 0
  %t5451 = extractvalue { i64, i1 } %t5450, 1
  br i1 %t5451, label %szbad5452, label %szok5453
szbad5452:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5453:
  store i64 %t5449, ptr %v5441
  br label %endif5442
else5446:
  br label %endif5442
endif5442:
  %t5455 = load i64, ptr %v5441
  %t5456 = icmp sge i64 %t5455, 0
  store i1 %t5456, ptr %v5457
  br i1 %t5456, label %rhs5458, label %done5459
rhs5458:
  %t5460 = load i64, ptr %v5441
  %t5461 = load i64, ptr %v5439
  %t5462 = icmp slt i64 %t5460, %t5461
  store i1 %t5462, ptr %v5457
  br label %done5459
done5459:
  %t5463 = load i1, ptr %v5457
  br i1 %t5463, label %then5464, label %else5465
then5464:
  %t5466 = load i64, ptr %v5441
  %t5467 = getelementptr %List, ptr %v5435, i32 0, i32 0
  %t5468 = load i64, ptr %t5467
  %t5469 = call i64 @__niv_idx(i64 %t5468, i64 %t5466, ptr @.s196)
  %t5470 = getelementptr %List, ptr %v5435, i32 0, i32 2
  %t5471 = load ptr, ptr %t5470
  %t5472 = getelementptr %"S.Json", ptr %t5471, i64 %t5469
  %t5473 = load %"S.Json", ptr %t5472
  %t5474 = insertvalue { i8, %"S.Json" } undef, i8 1, 0
  %t5475 = insertvalue { i8, %"S.Json" } %t5474, %"S.Json" %t5473, 1
  ret { i8, %"S.Json" } %t5475
else5465:
  br label %endif5454
endif5454:
  br label %mend5429
mnext5431:
  br label %mend5429
mend5429:
  %t5476 = insertvalue %"S.Json" undef, i32 0, 0
  %t5477 = insertvalue { i8, %"S.Json" } undef, i8 0, 0
  %t5478 = insertvalue { i8, %"S.Json" } %t5477, %"S.Json" %t5476, 1
  ret { i8, %"S.Json" } %t5478
}
define i1 @"nv.json_is_list"(%"S.Json" %a0) {
entry:
  %v5479 = alloca %"S.Json"
  %v5487 = alloca %List
  store %"S.Json" %a0, ptr %v5479
  br label %start
start:
  %t5480 = load %"S.Json", ptr %v5479
  %t5484 = extractvalue %"S.Json" %t5480, 0
  %t5485 = icmp eq i32 %t5484, 5
  %t5486 = extractvalue %"S.Json" %t5480, 5
  br i1 %t5485, label %mbody5482, label %mnext5483
mbody5482:
  %t5488 = call %List @"clone.List_of_Json"(%List %t5486)
  store %List %t5488, ptr %v5487
  ret i1 true
mnext5483:
  br label %mend5481
mend5481:
  ret i1 false
}
define { i8, %"S.Json" } @"nv.json_dig"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5489 = alloca %"S.Json"
  %v5490 = alloca ptr
  %v5492 = alloca %"S.Json"
  %v5494 = alloca %List
  %v5498 = alloca i64
  %v5507 = alloca ptr
  %v5515 = alloca { i8, i64, ptr }
  %v5517 = alloca { i8, i64, ptr }
  %v5521 = alloca { i8, %"S.Json" }
  %v5526 = alloca i1
  store %"S.Json" %a0, ptr %v5489
  store ptr %a1, ptr %v5490
  br label %start
start:
  %t5491 = load %"S.Json", ptr %v5489
  store %"S.Json" %t5491, ptr %v5492
  %t5493 = load ptr, ptr %v5490
  call void @nv_split(ptr %v5494, ptr %t5493, ptr @.s179)
  %t5495 = load %List, ptr %v5494
  %t5496 = extractvalue %List %t5495, 0
  %t5497 = extractvalue %List %t5495, 2
  store i64 0, ptr %v5498
  br label %fhead5499
fhead5499:
  %t5503 = load i64, ptr %v5498
  %t5504 = icmp slt i64 %t5503, %t5496
  br i1 %t5504, label %fbody5500, label %fdone5502
fbody5500:
  %t5505 = getelementptr ptr, ptr %t5497, i64 %t5503
  %t5506 = load ptr, ptr %t5505
  store ptr %t5506, ptr %v5507
  %t5509 = load ptr, ptr %v5507
  %t5511 = call i32 @strcmp(ptr %t5509, ptr @.s2)
  %t5510 = icmp eq i32 %t5511, 0
  br i1 %t5510, label %then5512, label %else5513
then5512:
  br label %fstep5501
else5513:
  br label %endif5508
endif5508:
  %t5514 = load ptr, ptr %v5507
  call void @nv_parse_int(ptr %v5515, ptr %t5514)
  %t5516 = load { i8, i64, ptr }, ptr %v5515
  store { i8, i64, ptr } %t5516, ptr %v5517
  %t5518 = insertvalue %"S.Json" undef, i32 0, 0
  %t5519 = insertvalue { i8, %"S.Json" } undef, i8 0, 0
  %t5520 = insertvalue { i8, %"S.Json" } %t5519, %"S.Json" %t5518, 1
  store { i8, %"S.Json" } %t5520, ptr %v5521
  %t5523 = load { i8, i64, ptr }, ptr %v5517
  %t5524 = extractvalue { i8, i64, ptr } %t5523, 0
  %t5525 = icmp ne i8 %t5524, 0
  store i1 %t5525, ptr %v5526
  br i1 %t5525, label %rhs5527, label %done5528
rhs5527:
  %t5529 = load %"S.Json", ptr %v5492
  %t5530 = call i1 @"nv.json_is_list"(%"S.Json" %t5529)
  store i1 %t5530, ptr %v5526
  br label %done5528
done5528:
  %t5531 = load i1, ptr %v5526
  br i1 %t5531, label %then5532, label %else5533
then5532:
  %t5534 = load %"S.Json", ptr %v5492
  %t5535 = load { i8, i64, ptr }, ptr %v5517
  %t5536 = extractvalue { i8, i64, ptr } %t5535, 0
  %t5537 = icmp ne i8 %t5536, 0
  br i1 %t5537, label %unwok5538, label %unwbad5539
unwbad5539:
  %t5540 = extractvalue { i8, i64, ptr } %t5535, 2
  %t5541 = call ptr @__niv_cat(ptr @.s61, ptr %t5540)
  call void @__niv_crash(ptr %t5541)
  unreachable
unwok5538:
  %t5542 = extractvalue { i8, i64, ptr } %t5535, 1
  %t5543 = call { i8, %"S.Json" } @"nv.json_at"(%"S.Json" %t5534, i64 %t5542)
  store { i8, %"S.Json" } %t5543, ptr %v5521
  br label %endif5522
else5533:
  %t5544 = load %"S.Json", ptr %v5492
  %t5545 = load ptr, ptr %v5507
  %t5546 = call { i8, %"S.Json" } @"nv.json_get"(%"S.Json" %t5544, ptr %t5545)
  store { i8, %"S.Json" } %t5546, ptr %v5521
  br label %endif5522
endif5522:
  %t5548 = load { i8, %"S.Json" }, ptr %v5521
  %t5549 = extractvalue { i8, %"S.Json" } %t5548, 0
  %t5550 = icmp ne i8 %t5549, 0
  %t5551 = xor i1 %t5550, true
  br i1 %t5551, label %then5552, label %else5553
then5552:
  %t5554 = insertvalue %"S.Json" undef, i32 0, 0
  %t5555 = insertvalue { i8, %"S.Json" } undef, i8 0, 0
  %t5556 = insertvalue { i8, %"S.Json" } %t5555, %"S.Json" %t5554, 1
  ret { i8, %"S.Json" } %t5556
else5553:
  br label %endif5547
endif5547:
  %t5557 = load { i8, %"S.Json" }, ptr %v5521
  %t5558 = extractvalue { i8, %"S.Json" } %t5557, 0
  %t5559 = icmp ne i8 %t5558, 0
  br i1 %t5559, label %unwok5560, label %unwbad5561
unwbad5561:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok5560:
  %t5562 = extractvalue { i8, %"S.Json" } %t5557, 1
  store %"S.Json" %t5562, ptr %v5492
  br label %fstep5501
fstep5501:
  %t5563 = load i64, ptr %v5498
  %t5564 = add i64 %t5563, 1
  store i64 %t5564, ptr %v5498
  br label %fhead5499
fdone5502:
  %t5565 = load %"S.Json", ptr %v5492
  %t5566 = insertvalue { i8, %"S.Json" } undef, i8 1, 0
  %t5567 = insertvalue { i8, %"S.Json" } %t5566, %"S.Json" %t5565, 1
  ret { i8, %"S.Json" } %t5567
}
define { i8, ptr } @"nv.json_as_text"(%"S.Json" %a0) {
entry:
  %v5568 = alloca %"S.Json"
  %v5576 = alloca ptr
  store %"S.Json" %a0, ptr %v5568
  br label %start
start:
  %t5569 = load %"S.Json", ptr %v5568
  %t5573 = extractvalue %"S.Json" %t5569, 0
  %t5574 = icmp eq i32 %t5573, 4
  %t5575 = extractvalue %"S.Json" %t5569, 4
  br i1 %t5574, label %mbody5571, label %mnext5572
mbody5571:
  store ptr %t5575, ptr %v5576
  %t5577 = load ptr, ptr %v5576
  %t5578 = insertvalue { i8, ptr } undef, i8 1, 0
  %t5579 = insertvalue { i8, ptr } %t5578, ptr %t5577, 1
  ret { i8, ptr } %t5579
mnext5572:
  br label %mend5570
mend5570:
  %t5580 = insertvalue { i8, ptr } undef, i8 0, 0
  %t5581 = insertvalue { i8, ptr } %t5580, ptr @.s2, 1
  ret { i8, ptr } %t5581
}
define { i8, i64 } @"nv.json_as_int"(%"S.Json" %a0) {
entry:
  %v5582 = alloca %"S.Json"
  %v5590 = alloca i64
  %v5601 = alloca double
  %v5607 = alloca i1
  store %"S.Json" %a0, ptr %v5582
  br label %start
start:
  %t5583 = load %"S.Json", ptr %v5582
  %t5587 = extractvalue %"S.Json" %t5583, 0
  %t5588 = icmp eq i32 %t5587, 2
  %t5589 = extractvalue %"S.Json" %t5583, 2
  br i1 %t5588, label %mbody5585, label %mnext5586
mbody5585:
  store i64 %t5589, ptr %v5590
  %t5591 = load i64, ptr %v5590
  %t5592 = insertvalue { i8, i64 } undef, i8 1, 0
  %t5593 = insertvalue { i8, i64 } %t5592, i64 %t5591, 1
  ret { i8, i64 } %t5593
mnext5586:
  br label %mend5584
mend5584:
  %t5594 = load %"S.Json", ptr %v5582
  %t5598 = extractvalue %"S.Json" %t5594, 0
  %t5599 = icmp eq i32 %t5598, 3
  %t5600 = extractvalue %"S.Json" %t5594, 3
  br i1 %t5599, label %mbody5596, label %mnext5597
mbody5596:
  store double %t5600, ptr %v5601
  %t5603 = load double, ptr %v5601
  %t5604 = call double @llvm.fabs.f64(double %t5603)
  %t5605 = call double @strtod(ptr @.s225, ptr null)
  %t5606 = fcmp olt double %t5604, %t5605
  store i1 %t5606, ptr %v5607
  br i1 %t5606, label %rhs5608, label %done5609
rhs5608:
  %t5610 = load double, ptr %v5601
  %t5611 = call double @llvm.floor.f64(double %t5610)
  %t5612 = call i64 @llvm.fptosi.sat.i64.f64(double %t5611)
  %t5613 = sitofp i64 %t5612 to double
  %t5614 = load double, ptr %v5601
  %t5615 = fcmp oeq double %t5613, %t5614
  store i1 %t5615, ptr %v5607
  br label %done5609
done5609:
  %t5616 = load i1, ptr %v5607
  br i1 %t5616, label %then5617, label %else5618
then5617:
  %t5619 = load double, ptr %v5601
  %t5620 = call double @llvm.floor.f64(double %t5619)
  %t5621 = call i64 @llvm.fptosi.sat.i64.f64(double %t5620)
  %t5622 = insertvalue { i8, i64 } undef, i8 1, 0
  %t5623 = insertvalue { i8, i64 } %t5622, i64 %t5621, 1
  ret { i8, i64 } %t5623
else5618:
  br label %endif5602
endif5602:
  br label %mend5595
mnext5597:
  br label %mend5595
mend5595:
  %t5624 = insertvalue { i8, i64 } undef, i8 0, 0
  %t5625 = insertvalue { i8, i64 } %t5624, i64 0, 1
  ret { i8, i64 } %t5625
}
define { i8, double } @"nv.json_as_float"(%"S.Json" %a0) {
entry:
  %v5626 = alloca %"S.Json"
  %v5634 = alloca i64
  %v5646 = alloca double
  store %"S.Json" %a0, ptr %v5626
  br label %start
start:
  %t5627 = load %"S.Json", ptr %v5626
  %t5631 = extractvalue %"S.Json" %t5627, 0
  %t5632 = icmp eq i32 %t5631, 2
  %t5633 = extractvalue %"S.Json" %t5627, 2
  br i1 %t5632, label %mbody5629, label %mnext5630
mbody5629:
  store i64 %t5633, ptr %v5634
  %t5635 = load i64, ptr %v5634
  %t5636 = sitofp i64 %t5635 to double
  %t5637 = insertvalue { i8, double } undef, i8 1, 0
  %t5638 = insertvalue { i8, double } %t5637, double %t5636, 1
  ret { i8, double } %t5638
mnext5630:
  br label %mend5628
mend5628:
  %t5639 = load %"S.Json", ptr %v5626
  %t5643 = extractvalue %"S.Json" %t5639, 0
  %t5644 = icmp eq i32 %t5643, 3
  %t5645 = extractvalue %"S.Json" %t5639, 3
  br i1 %t5644, label %mbody5641, label %mnext5642
mbody5641:
  store double %t5645, ptr %v5646
  %t5647 = load double, ptr %v5646
  %t5648 = insertvalue { i8, double } undef, i8 1, 0
  %t5649 = insertvalue { i8, double } %t5648, double %t5647, 1
  ret { i8, double } %t5649
mnext5642:
  br label %mend5640
mend5640:
  %t5650 = insertvalue { i8, double } undef, i8 0, 0
  %t5651 = insertvalue { i8, double } %t5650, double 0.0, 1
  ret { i8, double } %t5651
}
define { i8, i1 } @"nv.json_as_bool"(%"S.Json" %a0) {
entry:
  %v5652 = alloca %"S.Json"
  %v5660 = alloca i1
  store %"S.Json" %a0, ptr %v5652
  br label %start
start:
  %t5653 = load %"S.Json", ptr %v5652
  %t5657 = extractvalue %"S.Json" %t5653, 0
  %t5658 = icmp eq i32 %t5657, 1
  %t5659 = extractvalue %"S.Json" %t5653, 1
  br i1 %t5658, label %mbody5655, label %mnext5656
mbody5655:
  store i1 %t5659, ptr %v5660
  %t5661 = load i1, ptr %v5660
  %t5662 = insertvalue { i8, i1 } undef, i8 1, 0
  %t5663 = insertvalue { i8, i1 } %t5662, i1 %t5661, 1
  ret { i8, i1 } %t5663
mnext5656:
  br label %mend5654
mend5654:
  %t5664 = insertvalue { i8, i1 } undef, i8 0, 0
  %t5665 = insertvalue { i8, i1 } %t5664, i1 false, 1
  ret { i8, i1 } %t5665
}
define { i8, ptr } @"nv.json_get_text"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5666 = alloca %"S.Json"
  %v5667 = alloca ptr
  %v5671 = alloca { i8, %"S.Json" }
  store %"S.Json" %a0, ptr %v5666
  store ptr %a1, ptr %v5667
  br label %start
start:
  %t5668 = load %"S.Json", ptr %v5666
  %t5669 = load ptr, ptr %v5667
  %t5670 = call { i8, %"S.Json" } @"nv.json_dig"(%"S.Json" %t5668, ptr %t5669)
  store { i8, %"S.Json" } %t5670, ptr %v5671
  %t5673 = load { i8, %"S.Json" }, ptr %v5671
  %t5674 = extractvalue { i8, %"S.Json" } %t5673, 0
  %t5675 = icmp ne i8 %t5674, 0
  %t5676 = xor i1 %t5675, true
  br i1 %t5676, label %then5677, label %else5678
then5677:
  %t5679 = insertvalue { i8, ptr } undef, i8 0, 0
  %t5680 = insertvalue { i8, ptr } %t5679, ptr @.s2, 1
  ret { i8, ptr } %t5680
else5678:
  br label %endif5672
endif5672:
  %t5681 = load { i8, %"S.Json" }, ptr %v5671
  %t5682 = extractvalue { i8, %"S.Json" } %t5681, 0
  %t5683 = icmp ne i8 %t5682, 0
  br i1 %t5683, label %unwok5684, label %unwbad5685
unwbad5685:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok5684:
  %t5686 = extractvalue { i8, %"S.Json" } %t5681, 1
  %t5687 = call { i8, ptr } @"nv.json_as_text"(%"S.Json" %t5686)
  ret { i8, ptr } %t5687
}
define { i8, i64 } @"nv.json_get_int"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5688 = alloca %"S.Json"
  %v5689 = alloca ptr
  %v5693 = alloca { i8, %"S.Json" }
  store %"S.Json" %a0, ptr %v5688
  store ptr %a1, ptr %v5689
  br label %start
start:
  %t5690 = load %"S.Json", ptr %v5688
  %t5691 = load ptr, ptr %v5689
  %t5692 = call { i8, %"S.Json" } @"nv.json_dig"(%"S.Json" %t5690, ptr %t5691)
  store { i8, %"S.Json" } %t5692, ptr %v5693
  %t5695 = load { i8, %"S.Json" }, ptr %v5693
  %t5696 = extractvalue { i8, %"S.Json" } %t5695, 0
  %t5697 = icmp ne i8 %t5696, 0
  %t5698 = xor i1 %t5697, true
  br i1 %t5698, label %then5699, label %else5700
then5699:
  %t5701 = insertvalue { i8, i64 } undef, i8 0, 0
  %t5702 = insertvalue { i8, i64 } %t5701, i64 0, 1
  ret { i8, i64 } %t5702
else5700:
  br label %endif5694
endif5694:
  %t5703 = load { i8, %"S.Json" }, ptr %v5693
  %t5704 = extractvalue { i8, %"S.Json" } %t5703, 0
  %t5705 = icmp ne i8 %t5704, 0
  br i1 %t5705, label %unwok5706, label %unwbad5707
unwbad5707:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok5706:
  %t5708 = extractvalue { i8, %"S.Json" } %t5703, 1
  %t5709 = call { i8, i64 } @"nv.json_as_int"(%"S.Json" %t5708)
  ret { i8, i64 } %t5709
}
define { i8, double } @"nv.json_get_float"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5710 = alloca %"S.Json"
  %v5711 = alloca ptr
  %v5715 = alloca { i8, %"S.Json" }
  store %"S.Json" %a0, ptr %v5710
  store ptr %a1, ptr %v5711
  br label %start
start:
  %t5712 = load %"S.Json", ptr %v5710
  %t5713 = load ptr, ptr %v5711
  %t5714 = call { i8, %"S.Json" } @"nv.json_dig"(%"S.Json" %t5712, ptr %t5713)
  store { i8, %"S.Json" } %t5714, ptr %v5715
  %t5717 = load { i8, %"S.Json" }, ptr %v5715
  %t5718 = extractvalue { i8, %"S.Json" } %t5717, 0
  %t5719 = icmp ne i8 %t5718, 0
  %t5720 = xor i1 %t5719, true
  br i1 %t5720, label %then5721, label %else5722
then5721:
  %t5723 = insertvalue { i8, double } undef, i8 0, 0
  %t5724 = insertvalue { i8, double } %t5723, double 0.0, 1
  ret { i8, double } %t5724
else5722:
  br label %endif5716
endif5716:
  %t5725 = load { i8, %"S.Json" }, ptr %v5715
  %t5726 = extractvalue { i8, %"S.Json" } %t5725, 0
  %t5727 = icmp ne i8 %t5726, 0
  br i1 %t5727, label %unwok5728, label %unwbad5729
unwbad5729:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok5728:
  %t5730 = extractvalue { i8, %"S.Json" } %t5725, 1
  %t5731 = call { i8, double } @"nv.json_as_float"(%"S.Json" %t5730)
  ret { i8, double } %t5731
}
define { i8, i1 } @"nv.json_get_bool"(%"S.Json" %a0, ptr %a1) {
entry:
  %v5732 = alloca %"S.Json"
  %v5733 = alloca ptr
  %v5737 = alloca { i8, %"S.Json" }
  store %"S.Json" %a0, ptr %v5732
  store ptr %a1, ptr %v5733
  br label %start
start:
  %t5734 = load %"S.Json", ptr %v5732
  %t5735 = load ptr, ptr %v5733
  %t5736 = call { i8, %"S.Json" } @"nv.json_dig"(%"S.Json" %t5734, ptr %t5735)
  store { i8, %"S.Json" } %t5736, ptr %v5737
  %t5739 = load { i8, %"S.Json" }, ptr %v5737
  %t5740 = extractvalue { i8, %"S.Json" } %t5739, 0
  %t5741 = icmp ne i8 %t5740, 0
  %t5742 = xor i1 %t5741, true
  br i1 %t5742, label %then5743, label %else5744
then5743:
  %t5745 = insertvalue { i8, i1 } undef, i8 0, 0
  %t5746 = insertvalue { i8, i1 } %t5745, i1 false, 1
  ret { i8, i1 } %t5746
else5744:
  br label %endif5738
endif5738:
  %t5747 = load { i8, %"S.Json" }, ptr %v5737
  %t5748 = extractvalue { i8, %"S.Json" } %t5747, 0
  %t5749 = icmp ne i8 %t5748, 0
  br i1 %t5749, label %unwok5750, label %unwbad5751
unwbad5751:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok5750:
  %t5752 = extractvalue { i8, %"S.Json" } %t5747, 1
  %t5753 = call { i8, i1 } @"nv.json_as_bool"(%"S.Json" %t5752)
  ret { i8, i1 } %t5753
}
define %List @"nv.json_items"(%"S.Json" %a0) {
entry:
  %v5754 = alloca %"S.Json"
  %v5762 = alloca %List
  %v5766 = alloca %List
  store %"S.Json" %a0, ptr %v5754
  br label %start
start:
  %t5755 = load %"S.Json", ptr %v5754
  %t5759 = extractvalue %"S.Json" %t5755, 0
  %t5760 = icmp eq i32 %t5759, 5
  %t5761 = extractvalue %"S.Json" %t5755, 5
  br i1 %t5760, label %mbody5757, label %mnext5758
mbody5757:
  %t5763 = call %List @"clone.List_of_Json"(%List %t5761)
  store %List %t5763, ptr %v5762
  %t5764 = load %List, ptr %v5762
  %t5765 = call %List @"clone.List_of_Json"(%List %t5764)
  ret %List %t5765
mnext5758:
  br label %mend5756
mend5756:
  store %List zeroinitializer, ptr %v5766
  %t5767 = load %List, ptr %v5766
  %t5768 = call %List @"clone.List_of_Json"(%List %t5767)
  ret %List %t5768
}
define %List @"nv.json_keys"(%"S.Json" %a0) {
entry:
  %v5769 = alloca %"S.Json"
  %v5778 = alloca %List
  %v5780 = alloca %List
  %v5784 = alloca %List
  store %"S.Json" %a0, ptr %v5769
  br label %start
start:
  %t5770 = load %"S.Json", ptr %v5769
  %t5774 = extractvalue %"S.Json" %t5770, 0
  %t5775 = icmp eq i32 %t5774, 6
  %t5776 = extractvalue %"S.Json" %t5770, 6
  %t5777 = extractvalue %"S.Json" %t5770, 7
  br i1 %t5775, label %mbody5772, label %mnext5773
mbody5772:
  %t5779 = call %List @"clone.List_of_String"(%List %t5776)
  store %List %t5779, ptr %v5778
  %t5781 = call %List @"clone.List_of_Json"(%List %t5777)
  store %List %t5781, ptr %v5780
  %t5782 = load %List, ptr %v5778
  %t5783 = call %List @"clone.List_of_String"(%List %t5782)
  ret %List %t5783
mnext5773:
  br label %mend5771
mend5771:
  store %List zeroinitializer, ptr %v5784
  %t5785 = load %List, ptr %v5784
  %t5786 = call %List @"clone.List_of_String"(%List %t5785)
  ret %List %t5786
}
define i1 @"nv.json_is_null"(%"S.Json" %a0) {
entry:
  %v5787 = alloca %"S.Json"
  store %"S.Json" %a0, ptr %v5787
  br label %start
start:
  %t5788 = load %"S.Json", ptr %v5787
  %t5792 = extractvalue %"S.Json" %t5788, 0
  %t5793 = icmp eq i32 %t5792, 0
  br i1 %t5793, label %mbody5790, label %mnext5791
mbody5790:
  ret i1 true
mnext5791:
  br label %mend5789
mend5789:
  ret i1 false
}
define ptr @"nv.json_pretty"(%"S.Json" %a0) {
entry:
  %v5794 = alloca %"S.Json"
  store %"S.Json" %a0, ptr %v5794
  br label %start
start:
  %t5795 = load %"S.Json", ptr %v5794
  %t5796 = call ptr @"nv.json_text"(%"S.Json" %t5795, i1 true)
  ret ptr %t5796
}
define ptr @"nv.json_compact"(%"S.Json" %a0) {
entry:
  %v5797 = alloca %"S.Json"
  store %"S.Json" %a0, ptr %v5797
  br label %start
start:
  %t5798 = load %"S.Json", ptr %v5797
  %t5799 = call ptr @"nv.json_text"(%"S.Json" %t5798, i1 false)
  ret ptr %t5799
}
define %List @"nv.h_bytes"(ptr %a0) {
entry:
  %v5800 = alloca ptr
  %v5801 = alloca %List
  %v5803 = alloca %List
  %v5807 = alloca i64
  %v5816 = alloca i32
  %v5819 = alloca i64
  %v5826 = alloca i64
  %v5841 = alloca i64
  %v5852 = alloca i64
  %v5867 = alloca i64
  %v5882 = alloca i64
  %v5893 = alloca i64
  %v5904 = alloca i64
  %v5919 = alloca i64
  %v5934 = alloca i64
  %v5945 = alloca i64
  store ptr %a0, ptr %v5800
  br label %start
start:
  store %List zeroinitializer, ptr %v5801
  %t5802 = load ptr, ptr %v5800
  call void @nv_chars(ptr %v5803, ptr %t5802)
  %t5804 = load %List, ptr %v5803
  %t5805 = extractvalue %List %t5804, 0
  %t5806 = extractvalue %List %t5804, 2
  store i64 0, ptr %v5807
  br label %fhead5808
fhead5808:
  %t5812 = load i64, ptr %v5807
  %t5813 = icmp slt i64 %t5812, %t5805
  br i1 %t5813, label %fbody5809, label %fdone5811
fbody5809:
  %t5814 = getelementptr i32, ptr %t5806, i64 %t5812
  %t5815 = load i32, ptr %t5814
  store i32 %t5815, ptr %v5816
  %t5817 = load i32, ptr %v5816
  %t5818 = zext i32 %t5817 to i64
  store i64 %t5818, ptr %v5819
  %t5821 = load i64, ptr %v5819
  %t5822 = icmp slt i64 %t5821, 128
  br i1 %t5822, label %then5823, label %else5824
then5823:
  %t5825 = load i64, ptr %v5819
  store i64 %t5825, ptr %v5826
  call void @__niv_push(ptr %v5801, ptr %v5826, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif5820
else5824:
  %t5827 = load i64, ptr %v5819
  %t5828 = icmp slt i64 %t5827, 2048
  br i1 %t5828, label %then5829, label %else5830
then5829:
  %t5831 = load i64, ptr %v5819
  %t5833 = icmp eq i64 64, 0
  br i1 %t5833, label %div05834, label %divok5835
div05834:
  call void @__niv_div0()
  unreachable
divok5835:
  %t5832 = sdiv i64 %t5831, 64
  %t5837 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 192, i64 %t5832)
  %t5836 = extractvalue { i64, i1 } %t5837, 0
  %t5838 = extractvalue { i64, i1 } %t5837, 1
  br i1 %t5838, label %szbad5839, label %szok5840
szbad5839:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5840:
  store i64 %t5836, ptr %v5841
  call void @__niv_push(ptr %v5801, ptr %v5841, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5842 = load i64, ptr %v5819
  %t5844 = icmp eq i64 64, 0
  br i1 %t5844, label %div05845, label %divok5846
div05845:
  call void @__niv_div0()
  unreachable
divok5846:
  %t5843 = srem i64 %t5842, 64
  %t5848 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5843)
  %t5847 = extractvalue { i64, i1 } %t5848, 0
  %t5849 = extractvalue { i64, i1 } %t5848, 1
  br i1 %t5849, label %szbad5850, label %szok5851
szbad5850:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5851:
  store i64 %t5847, ptr %v5852
  call void @__niv_push(ptr %v5801, ptr %v5852, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif5820
else5830:
  %t5853 = load i64, ptr %v5819
  %t5854 = icmp slt i64 %t5853, 65536
  br i1 %t5854, label %then5855, label %else5856
then5855:
  %t5857 = load i64, ptr %v5819
  %t5859 = icmp eq i64 4096, 0
  br i1 %t5859, label %div05860, label %divok5861
div05860:
  call void @__niv_div0()
  unreachable
divok5861:
  %t5858 = sdiv i64 %t5857, 4096
  %t5863 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 224, i64 %t5858)
  %t5862 = extractvalue { i64, i1 } %t5863, 0
  %t5864 = extractvalue { i64, i1 } %t5863, 1
  br i1 %t5864, label %szbad5865, label %szok5866
szbad5865:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5866:
  store i64 %t5862, ptr %v5867
  call void @__niv_push(ptr %v5801, ptr %v5867, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5868 = load i64, ptr %v5819
  %t5870 = icmp eq i64 64, 0
  br i1 %t5870, label %div05871, label %divok5872
div05871:
  call void @__niv_div0()
  unreachable
divok5872:
  %t5869 = sdiv i64 %t5868, 64
  %t5874 = icmp eq i64 64, 0
  br i1 %t5874, label %div05875, label %divok5876
div05875:
  call void @__niv_div0()
  unreachable
divok5876:
  %t5873 = srem i64 %t5869, 64
  %t5878 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5873)
  %t5877 = extractvalue { i64, i1 } %t5878, 0
  %t5879 = extractvalue { i64, i1 } %t5878, 1
  br i1 %t5879, label %szbad5880, label %szok5881
szbad5880:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5881:
  store i64 %t5877, ptr %v5882
  call void @__niv_push(ptr %v5801, ptr %v5882, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5883 = load i64, ptr %v5819
  %t5885 = icmp eq i64 64, 0
  br i1 %t5885, label %div05886, label %divok5887
div05886:
  call void @__niv_div0()
  unreachable
divok5887:
  %t5884 = srem i64 %t5883, 64
  %t5889 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5884)
  %t5888 = extractvalue { i64, i1 } %t5889, 0
  %t5890 = extractvalue { i64, i1 } %t5889, 1
  br i1 %t5890, label %szbad5891, label %szok5892
szbad5891:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5892:
  store i64 %t5888, ptr %v5893
  call void @__niv_push(ptr %v5801, ptr %v5893, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif5820
else5856:
  %t5894 = load i64, ptr %v5819
  %t5896 = icmp eq i64 262144, 0
  br i1 %t5896, label %div05897, label %divok5898
div05897:
  call void @__niv_div0()
  unreachable
divok5898:
  %t5895 = sdiv i64 %t5894, 262144
  %t5900 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 240, i64 %t5895)
  %t5899 = extractvalue { i64, i1 } %t5900, 0
  %t5901 = extractvalue { i64, i1 } %t5900, 1
  br i1 %t5901, label %szbad5902, label %szok5903
szbad5902:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5903:
  store i64 %t5899, ptr %v5904
  call void @__niv_push(ptr %v5801, ptr %v5904, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5905 = load i64, ptr %v5819
  %t5907 = icmp eq i64 4096, 0
  br i1 %t5907, label %div05908, label %divok5909
div05908:
  call void @__niv_div0()
  unreachable
divok5909:
  %t5906 = sdiv i64 %t5905, 4096
  %t5911 = icmp eq i64 64, 0
  br i1 %t5911, label %div05912, label %divok5913
div05912:
  call void @__niv_div0()
  unreachable
divok5913:
  %t5910 = srem i64 %t5906, 64
  %t5915 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5910)
  %t5914 = extractvalue { i64, i1 } %t5915, 0
  %t5916 = extractvalue { i64, i1 } %t5915, 1
  br i1 %t5916, label %szbad5917, label %szok5918
szbad5917:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5918:
  store i64 %t5914, ptr %v5919
  call void @__niv_push(ptr %v5801, ptr %v5919, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5920 = load i64, ptr %v5819
  %t5922 = icmp eq i64 64, 0
  br i1 %t5922, label %div05923, label %divok5924
div05923:
  call void @__niv_div0()
  unreachable
divok5924:
  %t5921 = sdiv i64 %t5920, 64
  %t5926 = icmp eq i64 64, 0
  br i1 %t5926, label %div05927, label %divok5928
div05927:
  call void @__niv_div0()
  unreachable
divok5928:
  %t5925 = srem i64 %t5921, 64
  %t5930 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5925)
  %t5929 = extractvalue { i64, i1 } %t5930, 0
  %t5931 = extractvalue { i64, i1 } %t5930, 1
  br i1 %t5931, label %szbad5932, label %szok5933
szbad5932:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5933:
  store i64 %t5929, ptr %v5934
  call void @__niv_push(ptr %v5801, ptr %v5934, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t5935 = load i64, ptr %v5819
  %t5937 = icmp eq i64 64, 0
  br i1 %t5937, label %div05938, label %divok5939
div05938:
  call void @__niv_div0()
  unreachable
divok5939:
  %t5936 = srem i64 %t5935, 64
  %t5941 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 128, i64 %t5936)
  %t5940 = extractvalue { i64, i1 } %t5941, 0
  %t5942 = extractvalue { i64, i1 } %t5941, 1
  br i1 %t5942, label %szbad5943, label %szok5944
szbad5943:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5944:
  store i64 %t5940, ptr %v5945
  call void @__niv_push(ptr %v5801, ptr %v5945, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif5820
endif5820:
  br label %fstep5810
fstep5810:
  %t5946 = load i64, ptr %v5807
  %t5947 = add i64 %t5946, 1
  store i64 %t5947, ptr %v5807
  br label %fhead5808
fdone5811:
  %t5948 = load %List, ptr %v5801
  %t5949 = call %List @"clone.List_of_Int"(%List %t5948)
  ret %List %t5949
}
define i64 @"nv.h_m32"() {
entry:
  br label %start
start:
  ret i64 4294967295
}
define i64 @"nv.h_add"(i64 %a0, i64 %a1) {
entry:
  %v5950 = alloca i64
  %v5951 = alloca i64
  store i64 %a0, ptr %v5950
  store i64 %a1, ptr %v5951
  br label %start
start:
  %t5952 = load i64, ptr %v5950
  %t5953 = load i64, ptr %v5951
  %t5955 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5952, i64 %t5953)
  %t5954 = extractvalue { i64, i1 } %t5955, 0
  %t5956 = extractvalue { i64, i1 } %t5955, 1
  br i1 %t5956, label %szbad5957, label %szok5958
szbad5957:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok5958:
  %t5959 = and i64 %t5954, 4294967295
  ret i64 %t5959
}
define i64 @"nv.h_rotr"(i64 %a0, i64 %a1) {
entry:
  %v5960 = alloca i64
  %v5961 = alloca i64
  store i64 %a0, ptr %v5960
  store i64 %a1, ptr %v5961
  br label %start
start:
  %t5962 = load i64, ptr %v5960
  %t5964 = load i64, ptr %v5961
  %t5965 = icmp uge i64 %t5964, 64
  br i1 %t5965, label %szbad5966, label %szok5967
szbad5966:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok5967:
  %t5963 = ashr i64 %t5962, %t5964
  %t5969 = load i64, ptr %v5960
  %t5971 = load i64, ptr %v5961
  %t5973 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 32, i64 %t5971)
  %t5972 = extractvalue { i64, i1 } %t5973, 0
  %t5974 = extractvalue { i64, i1 } %t5973, 1
  br i1 %t5974, label %szbad5975, label %szok5976
szbad5975:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok5976:
  %t5977 = icmp uge i64 %t5972, 64
  br i1 %t5977, label %szbad5978, label %szok5979
szbad5978:
  call void @__niv_crash(ptr @.s227)
  unreachable
szok5979:
  %t5970 = shl i64 %t5969, %t5972
  %t5968 = or i64 %t5963, %t5970
  %t5980 = and i64 %t5968, 4294967295
  ret i64 %t5980
}
define i64 @"nv.h_rotl"(i64 %a0, i64 %a1) {
entry:
  %v5981 = alloca i64
  %v5982 = alloca i64
  store i64 %a0, ptr %v5981
  store i64 %a1, ptr %v5982
  br label %start
start:
  %t5983 = load i64, ptr %v5981
  %t5985 = load i64, ptr %v5982
  %t5986 = icmp uge i64 %t5985, 64
  br i1 %t5986, label %szbad5987, label %szok5988
szbad5987:
  call void @__niv_crash(ptr @.s227)
  unreachable
szok5988:
  %t5984 = shl i64 %t5983, %t5985
  %t5990 = load i64, ptr %v5981
  %t5992 = load i64, ptr %v5982
  %t5994 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 32, i64 %t5992)
  %t5993 = extractvalue { i64, i1 } %t5994, 0
  %t5995 = extractvalue { i64, i1 } %t5994, 1
  br i1 %t5995, label %szbad5996, label %szok5997
szbad5996:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok5997:
  %t5998 = icmp uge i64 %t5993, 64
  br i1 %t5998, label %szbad5999, label %szok6000
szbad5999:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok6000:
  %t5991 = ashr i64 %t5990, %t5993
  %t5989 = or i64 %t5984, %t5991
  %t6001 = and i64 %t5989, 4294967295
  ret i64 %t6001
}
define i64 @"nv.h_not"(i64 %a0) {
entry:
  %v6002 = alloca i64
  store i64 %a0, ptr %v6002
  br label %start
start:
  %t6003 = load i64, ptr %v6002
  %t6004 = xor i64 %t6003, 4294967295
  ret i64 %t6004
}
define ptr @"nv.h_hex8"(i64 %a0) {
entry:
  %v6005 = alloca i64
  %v6009 = alloca ptr
  store i64 %a0, ptr %v6005
  br label %start
start:
  %t6006 = load i64, ptr %v6005
  %t6007 = call ptr @"nv.h_hex"(i64 %t6006)
  %t6008 = call ptr @__niv_cat(ptr @.s228, ptr %t6007)
  store ptr %t6008, ptr %v6009
  %t6010 = load ptr, ptr %v6009
  %t6011 = load ptr, ptr %v6009
  %t6012 = call i64 @__niv_ulen(ptr %t6011)
  %t6014 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6012, i64 8)
  %t6013 = extractvalue { i64, i1 } %t6014, 0
  %t6015 = extractvalue { i64, i1 } %t6014, 1
  br i1 %t6015, label %szbad6016, label %szok6017
szbad6016:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6017:
  %t6018 = load ptr, ptr %v6009
  %t6019 = call i64 @__niv_ulen(ptr %t6018)
  %t6020 = call ptr @nv_slice(ptr %t6010, i64 %t6013, i64 %t6019)
  ret ptr %t6020
}
define ptr @"nv.h_hex2"(i64 %a0) {
entry:
  %v6021 = alloca i64
  %v6025 = alloca ptr
  store i64 %a0, ptr %v6021
  br label %start
start:
  %t6022 = load i64, ptr %v6021
  %t6023 = call ptr @"nv.h_hex"(i64 %t6022)
  %t6024 = call ptr @__niv_cat(ptr @.s229, ptr %t6023)
  store ptr %t6024, ptr %v6025
  %t6026 = load ptr, ptr %v6025
  %t6027 = load ptr, ptr %v6025
  %t6028 = call i64 @__niv_ulen(ptr %t6027)
  %t6030 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6028, i64 2)
  %t6029 = extractvalue { i64, i1 } %t6030, 0
  %t6031 = extractvalue { i64, i1 } %t6030, 1
  br i1 %t6031, label %szbad6032, label %szok6033
szbad6032:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6033:
  %t6034 = load ptr, ptr %v6025
  %t6035 = call i64 @__niv_ulen(ptr %t6034)
  %t6036 = call ptr @nv_slice(ptr %t6026, i64 %t6029, i64 %t6035)
  ret ptr %t6036
}
define %List @"nv.h_pad"(%List %a0, i1 %a1) {
entry:
  %v6037 = alloca %List
  %v6038 = alloca i1
  %v6041 = alloca %List
  %v6044 = alloca i64
  %v6045 = alloca i64
  %v6056 = alloca i64
  %v6063 = alloca i64
  %v6064 = alloca i64
  %v6065 = alloca i64
  %v6079 = alloca i64
  %v6102 = alloca i64
  store %List %a0, ptr %v6037
  store i1 %a1, ptr %v6038
  br label %start
start:
  %t6039 = load %List, ptr %v6037
  %t6040 = call %List @"clone.List_of_Int"(%List %t6039)
  store %List %t6040, ptr %v6041
  %t6042 = load %List, ptr %v6037
  %t6043 = extractvalue %List %t6042, 0
  store i64 %t6043, ptr %v6044
  store i64 128, ptr %v6045
  call void @__niv_push(ptr %v6041, ptr %v6045, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %head6046
head6046:
  %t6049 = load %List, ptr %v6041
  %t6050 = extractvalue %List %t6049, 0
  %t6052 = icmp eq i64 64, 0
  br i1 %t6052, label %div06053, label %divok6054
div06053:
  call void @__niv_div0()
  unreachable
divok6054:
  %t6051 = srem i64 %t6050, 64
  %t6055 = icmp ne i64 %t6051, 56
  br i1 %t6055, label %body6047, label %done6048
body6047:
  store i64 0, ptr %v6056
  call void @__niv_push(ptr %v6041, ptr %v6056, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %head6046
done6048:
  %t6057 = load i64, ptr %v6044
  %t6059 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6057, i64 8)
  %t6058 = extractvalue { i64, i1 } %t6059, 0
  %t6060 = extractvalue { i64, i1 } %t6059, 1
  br i1 %t6060, label %szbad6061, label %szok6062
szbad6061:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6062:
  store i64 %t6058, ptr %v6063
  store i64 0, ptr %v6064
  store i64 8, ptr %v6065
  br label %chead6066
chead6066:
  %t6070 = load i64, ptr %v6064
  %t6071 = load i64, ptr %v6065
  %t6072 = icmp slt i64 %t6070, %t6071
  br i1 %t6072, label %cbody6067, label %cdone6069
cbody6067:
  %t6073 = load i64, ptr %v6064
  %t6075 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 8, i64 %t6073)
  %t6074 = extractvalue { i64, i1 } %t6075, 0
  %t6076 = extractvalue { i64, i1 } %t6075, 1
  br i1 %t6076, label %szbad6077, label %szok6078
szbad6077:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6078:
  store i64 %t6074, ptr %v6079
  %t6081 = load i1, ptr %v6038
  br i1 %t6081, label %then6082, label %else6083
then6082:
  %t6084 = load i64, ptr %v6064
  %t6086 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 8, i64 %t6084)
  %t6085 = extractvalue { i64, i1 } %t6086, 0
  %t6087 = extractvalue { i64, i1 } %t6086, 1
  br i1 %t6087, label %szbad6088, label %szok6089
szbad6088:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6089:
  %t6091 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 56, i64 %t6085)
  %t6090 = extractvalue { i64, i1 } %t6091, 0
  %t6092 = extractvalue { i64, i1 } %t6091, 1
  br i1 %t6092, label %szbad6093, label %szok6094
szbad6093:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6094:
  store i64 %t6090, ptr %v6079
  br label %endif6080
else6083:
  br label %endif6080
endif6080:
  %t6095 = load i64, ptr %v6063
  %t6097 = load i64, ptr %v6079
  %t6098 = icmp uge i64 %t6097, 64
  br i1 %t6098, label %szbad6099, label %szok6100
szbad6099:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok6100:
  %t6096 = ashr i64 %t6095, %t6097
  %t6101 = and i64 %t6096, 255
  store i64 %t6101, ptr %v6102
  call void @__niv_push(ptr %v6041, ptr %v6102, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %cstep6068
cstep6068:
  %t6103 = load i64, ptr %v6064
  %t6104 = add i64 %t6103, 1
  store i64 %t6104, ptr %v6064
  br label %chead6066
cdone6069:
  %t6105 = load %List, ptr %v6041
  %t6106 = call %List @"clone.List_of_Int"(%List %t6105)
  ret %List %t6106
}
define ptr @"nv.hash_sha256"(ptr %a0) {
entry:
  %v6107 = alloca ptr
  %v6108 = alloca %List
  %v6109 = alloca i64
  %v6110 = alloca i64
  %v6111 = alloca i64
  %v6112 = alloca i64
  %v6113 = alloca i64
  %v6114 = alloca i64
  %v6115 = alloca i64
  %v6116 = alloca i64
  %v6117 = alloca i64
  %v6118 = alloca i64
  %v6119 = alloca i64
  %v6120 = alloca i64
  %v6121 = alloca i64
  %v6122 = alloca i64
  %v6123 = alloca i64
  %v6124 = alloca i64
  %v6125 = alloca i64
  %v6126 = alloca i64
  %v6127 = alloca i64
  %v6128 = alloca i64
  %v6129 = alloca i64
  %v6130 = alloca i64
  %v6131 = alloca i64
  %v6132 = alloca i64
  %v6133 = alloca i64
  %v6134 = alloca i64
  %v6135 = alloca i64
  %v6136 = alloca i64
  %v6137 = alloca i64
  %v6138 = alloca i64
  %v6139 = alloca i64
  %v6140 = alloca i64
  %v6141 = alloca i64
  %v6142 = alloca i64
  %v6143 = alloca i64
  %v6144 = alloca i64
  %v6145 = alloca i64
  %v6146 = alloca i64
  %v6147 = alloca i64
  %v6148 = alloca i64
  %v6149 = alloca i64
  %v6150 = alloca i64
  %v6151 = alloca i64
  %v6152 = alloca i64
  %v6153 = alloca i64
  %v6154 = alloca i64
  %v6155 = alloca i64
  %v6156 = alloca i64
  %v6157 = alloca i64
  %v6158 = alloca i64
  %v6159 = alloca i64
  %v6160 = alloca i64
  %v6161 = alloca i64
  %v6162 = alloca i64
  %v6163 = alloca i64
  %v6164 = alloca i64
  %v6165 = alloca i64
  %v6166 = alloca i64
  %v6167 = alloca i64
  %v6168 = alloca i64
  %v6169 = alloca i64
  %v6170 = alloca i64
  %v6171 = alloca i64
  %v6172 = alloca i64
  %v6174 = alloca %List
  %v6175 = alloca %List
  %v6176 = alloca i64
  %v6177 = alloca i64
  %v6178 = alloca i64
  %v6179 = alloca i64
  %v6180 = alloca i64
  %v6181 = alloca i64
  %v6182 = alloca i64
  %v6183 = alloca i64
  %v6185 = alloca %List
  %v6189 = alloca %List
  %v6190 = alloca i64
  %v6198 = alloca %List
  %v6199 = alloca i64
  %v6200 = alloca i64
  %v6220 = alloca i64
  %v6298 = alloca i64
  %v6301 = alloca i64
  %v6302 = alloca i64
  %v6357 = alloca i64
  %v6405 = alloca i64
  %v6437 = alloca i64
  %v6442 = alloca %List
  %v6443 = alloca i64
  %v6444 = alloca i64
  %v6478 = alloca i64
  %v6511 = alloca i64
  %v6541 = alloca i64
  %v6568 = alloca i64
  %v6616 = alloca i64
  %v6620 = alloca i64
  %v6621 = alloca %List
  %v6625 = alloca i64
  %v6633 = alloca i64
  %v6641 = alloca i64
  %v6649 = alloca i64
  %v6659 = alloca i64
  %v6667 = alloca i64
  %v6675 = alloca i64
  %v6683 = alloca i64
  %v6687 = alloca i64
  %v6688 = alloca i64
  %v6728 = alloca %List
  %v6729 = alloca i64
  %v6730 = alloca i64
  %v6747 = alloca ptr
  store ptr %a0, ptr %v6107
  br label %start
start:
  store %List zeroinitializer, ptr %v6108
  store i64 1116352408, ptr %v6109
  call void @__niv_push(ptr %v6108, ptr %v6109, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1899447441, ptr %v6110
  call void @__niv_push(ptr %v6108, ptr %v6110, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3049323471, ptr %v6111
  call void @__niv_push(ptr %v6108, ptr %v6111, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3921009573, ptr %v6112
  call void @__niv_push(ptr %v6108, ptr %v6112, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 961987163, ptr %v6113
  call void @__niv_push(ptr %v6108, ptr %v6113, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1508970993, ptr %v6114
  call void @__niv_push(ptr %v6108, ptr %v6114, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2453635748, ptr %v6115
  call void @__niv_push(ptr %v6108, ptr %v6115, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2870763221, ptr %v6116
  call void @__niv_push(ptr %v6108, ptr %v6116, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3624381080, ptr %v6117
  call void @__niv_push(ptr %v6108, ptr %v6117, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 310598401, ptr %v6118
  call void @__niv_push(ptr %v6108, ptr %v6118, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 607225278, ptr %v6119
  call void @__niv_push(ptr %v6108, ptr %v6119, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1426881987, ptr %v6120
  call void @__niv_push(ptr %v6108, ptr %v6120, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1925078388, ptr %v6121
  call void @__niv_push(ptr %v6108, ptr %v6121, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2162078206, ptr %v6122
  call void @__niv_push(ptr %v6108, ptr %v6122, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2614888103, ptr %v6123
  call void @__niv_push(ptr %v6108, ptr %v6123, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3248222580, ptr %v6124
  call void @__niv_push(ptr %v6108, ptr %v6124, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3835390401, ptr %v6125
  call void @__niv_push(ptr %v6108, ptr %v6125, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4022224774, ptr %v6126
  call void @__niv_push(ptr %v6108, ptr %v6126, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 264347078, ptr %v6127
  call void @__niv_push(ptr %v6108, ptr %v6127, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 604807628, ptr %v6128
  call void @__niv_push(ptr %v6108, ptr %v6128, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 770255983, ptr %v6129
  call void @__niv_push(ptr %v6108, ptr %v6129, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1249150122, ptr %v6130
  call void @__niv_push(ptr %v6108, ptr %v6130, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1555081692, ptr %v6131
  call void @__niv_push(ptr %v6108, ptr %v6131, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1996064986, ptr %v6132
  call void @__niv_push(ptr %v6108, ptr %v6132, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2554220882, ptr %v6133
  call void @__niv_push(ptr %v6108, ptr %v6133, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2821834349, ptr %v6134
  call void @__niv_push(ptr %v6108, ptr %v6134, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2952996808, ptr %v6135
  call void @__niv_push(ptr %v6108, ptr %v6135, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3210313671, ptr %v6136
  call void @__niv_push(ptr %v6108, ptr %v6136, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3336571891, ptr %v6137
  call void @__niv_push(ptr %v6108, ptr %v6137, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3584528711, ptr %v6138
  call void @__niv_push(ptr %v6108, ptr %v6138, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 113926993, ptr %v6139
  call void @__niv_push(ptr %v6108, ptr %v6139, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 338241895, ptr %v6140
  call void @__niv_push(ptr %v6108, ptr %v6140, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 666307205, ptr %v6141
  call void @__niv_push(ptr %v6108, ptr %v6141, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 773529912, ptr %v6142
  call void @__niv_push(ptr %v6108, ptr %v6142, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1294757372, ptr %v6143
  call void @__niv_push(ptr %v6108, ptr %v6143, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1396182291, ptr %v6144
  call void @__niv_push(ptr %v6108, ptr %v6144, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1695183700, ptr %v6145
  call void @__niv_push(ptr %v6108, ptr %v6145, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1986661051, ptr %v6146
  call void @__niv_push(ptr %v6108, ptr %v6146, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2177026350, ptr %v6147
  call void @__niv_push(ptr %v6108, ptr %v6147, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2456956037, ptr %v6148
  call void @__niv_push(ptr %v6108, ptr %v6148, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2730485921, ptr %v6149
  call void @__niv_push(ptr %v6108, ptr %v6149, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2820302411, ptr %v6150
  call void @__niv_push(ptr %v6108, ptr %v6150, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3259730800, ptr %v6151
  call void @__niv_push(ptr %v6108, ptr %v6151, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3345764771, ptr %v6152
  call void @__niv_push(ptr %v6108, ptr %v6152, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3516065817, ptr %v6153
  call void @__niv_push(ptr %v6108, ptr %v6153, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3600352804, ptr %v6154
  call void @__niv_push(ptr %v6108, ptr %v6154, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4094571909, ptr %v6155
  call void @__niv_push(ptr %v6108, ptr %v6155, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 275423344, ptr %v6156
  call void @__niv_push(ptr %v6108, ptr %v6156, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 430227734, ptr %v6157
  call void @__niv_push(ptr %v6108, ptr %v6157, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 506948616, ptr %v6158
  call void @__niv_push(ptr %v6108, ptr %v6158, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 659060556, ptr %v6159
  call void @__niv_push(ptr %v6108, ptr %v6159, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 883997877, ptr %v6160
  call void @__niv_push(ptr %v6108, ptr %v6160, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 958139571, ptr %v6161
  call void @__niv_push(ptr %v6108, ptr %v6161, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1322822218, ptr %v6162
  call void @__niv_push(ptr %v6108, ptr %v6162, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1537002063, ptr %v6163
  call void @__niv_push(ptr %v6108, ptr %v6163, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1747873779, ptr %v6164
  call void @__niv_push(ptr %v6108, ptr %v6164, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1955562222, ptr %v6165
  call void @__niv_push(ptr %v6108, ptr %v6165, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2024104815, ptr %v6166
  call void @__niv_push(ptr %v6108, ptr %v6166, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2227730452, ptr %v6167
  call void @__niv_push(ptr %v6108, ptr %v6167, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2361852424, ptr %v6168
  call void @__niv_push(ptr %v6108, ptr %v6168, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2428436474, ptr %v6169
  call void @__niv_push(ptr %v6108, ptr %v6169, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2756734187, ptr %v6170
  call void @__niv_push(ptr %v6108, ptr %v6170, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3204031479, ptr %v6171
  call void @__niv_push(ptr %v6108, ptr %v6171, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3329325298, ptr %v6172
  call void @__niv_push(ptr %v6108, ptr %v6172, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6173 = load %List, ptr %v6108
  store %List %t6173, ptr %v6174
  store %List zeroinitializer, ptr %v6175
  store i64 1779033703, ptr %v6176
  call void @__niv_push(ptr %v6175, ptr %v6176, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3144134277, ptr %v6177
  call void @__niv_push(ptr %v6175, ptr %v6177, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1013904242, ptr %v6178
  call void @__niv_push(ptr %v6175, ptr %v6178, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2773480762, ptr %v6179
  call void @__niv_push(ptr %v6175, ptr %v6179, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1359893119, ptr %v6180
  call void @__niv_push(ptr %v6175, ptr %v6180, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2600822924, ptr %v6181
  call void @__niv_push(ptr %v6175, ptr %v6181, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 528734635, ptr %v6182
  call void @__niv_push(ptr %v6175, ptr %v6182, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1541459225, ptr %v6183
  call void @__niv_push(ptr %v6175, ptr %v6183, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6184 = load %List, ptr %v6175
  store %List %t6184, ptr %v6185
  %t6186 = load ptr, ptr %v6107
  %t6187 = call %List @"nv.h_bytes"(ptr %t6186)
  %t6188 = call %List @"nv.h_pad"(%List %t6187, i1 true)
  store %List %t6188, ptr %v6189
  store i64 0, ptr %v6190
  br label %head6191
head6191:
  %t6194 = load i64, ptr %v6190
  %t6195 = load %List, ptr %v6189
  %t6196 = extractvalue %List %t6195, 0
  %t6197 = icmp slt i64 %t6194, %t6196
  br i1 %t6197, label %body6192, label %done6193
body6192:
  store %List zeroinitializer, ptr %v6198
  store i64 0, ptr %v6199
  store i64 16, ptr %v6200
  br label %chead6201
chead6201:
  %t6205 = load i64, ptr %v6199
  %t6206 = load i64, ptr %v6200
  %t6207 = icmp slt i64 %t6205, %t6206
  br i1 %t6207, label %cbody6202, label %cdone6204
cbody6202:
  %t6208 = load i64, ptr %v6190
  %t6209 = load i64, ptr %v6199
  %t6211 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 4, i64 %t6209)
  %t6210 = extractvalue { i64, i1 } %t6211, 0
  %t6212 = extractvalue { i64, i1 } %t6211, 1
  br i1 %t6212, label %szbad6213, label %szok6214
szbad6213:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6214:
  %t6216 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6208, i64 %t6210)
  %t6215 = extractvalue { i64, i1 } %t6216, 0
  %t6217 = extractvalue { i64, i1 } %t6216, 1
  br i1 %t6217, label %szbad6218, label %szok6219
szbad6218:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6219:
  store i64 %t6215, ptr %v6220
  %t6221 = load i64, ptr %v6220
  %t6222 = getelementptr %List, ptr %v6189, i32 0, i32 0
  %t6223 = load i64, ptr %t6222
  %t6224 = call i64 @__niv_idx(i64 %t6223, i64 %t6221, ptr @.s230)
  %t6225 = getelementptr %List, ptr %v6189, i32 0, i32 2
  %t6226 = load ptr, ptr %t6225
  %t6227 = getelementptr i64, ptr %t6226, i64 %t6224
  %t6228 = load i64, ptr %t6227
  %t6230 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6228, i64 16777216)
  %t6229 = extractvalue { i64, i1 } %t6230, 0
  %t6231 = extractvalue { i64, i1 } %t6230, 1
  br i1 %t6231, label %szbad6232, label %szok6233
szbad6232:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6233:
  %t6234 = load i64, ptr %v6220
  %t6236 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6234, i64 1)
  %t6235 = extractvalue { i64, i1 } %t6236, 0
  %t6237 = extractvalue { i64, i1 } %t6236, 1
  br i1 %t6237, label %szbad6238, label %szok6239
szbad6238:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6239:
  %t6240 = getelementptr %List, ptr %v6189, i32 0, i32 0
  %t6241 = load i64, ptr %t6240
  %t6242 = call i64 @__niv_idx(i64 %t6241, i64 %t6235, ptr @.s230)
  %t6243 = getelementptr %List, ptr %v6189, i32 0, i32 2
  %t6244 = load ptr, ptr %t6243
  %t6245 = getelementptr i64, ptr %t6244, i64 %t6242
  %t6246 = load i64, ptr %t6245
  %t6248 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6246, i64 65536)
  %t6247 = extractvalue { i64, i1 } %t6248, 0
  %t6249 = extractvalue { i64, i1 } %t6248, 1
  br i1 %t6249, label %szbad6250, label %szok6251
szbad6250:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6251:
  %t6253 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6229, i64 %t6247)
  %t6252 = extractvalue { i64, i1 } %t6253, 0
  %t6254 = extractvalue { i64, i1 } %t6253, 1
  br i1 %t6254, label %szbad6255, label %szok6256
szbad6255:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6256:
  %t6257 = load i64, ptr %v6220
  %t6259 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6257, i64 2)
  %t6258 = extractvalue { i64, i1 } %t6259, 0
  %t6260 = extractvalue { i64, i1 } %t6259, 1
  br i1 %t6260, label %szbad6261, label %szok6262
szbad6261:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6262:
  %t6263 = getelementptr %List, ptr %v6189, i32 0, i32 0
  %t6264 = load i64, ptr %t6263
  %t6265 = call i64 @__niv_idx(i64 %t6264, i64 %t6258, ptr @.s230)
  %t6266 = getelementptr %List, ptr %v6189, i32 0, i32 2
  %t6267 = load ptr, ptr %t6266
  %t6268 = getelementptr i64, ptr %t6267, i64 %t6265
  %t6269 = load i64, ptr %t6268
  %t6271 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6269, i64 256)
  %t6270 = extractvalue { i64, i1 } %t6271, 0
  %t6272 = extractvalue { i64, i1 } %t6271, 1
  br i1 %t6272, label %szbad6273, label %szok6274
szbad6273:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6274:
  %t6276 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6252, i64 %t6270)
  %t6275 = extractvalue { i64, i1 } %t6276, 0
  %t6277 = extractvalue { i64, i1 } %t6276, 1
  br i1 %t6277, label %szbad6278, label %szok6279
szbad6278:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6279:
  %t6280 = load i64, ptr %v6220
  %t6282 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6280, i64 3)
  %t6281 = extractvalue { i64, i1 } %t6282, 0
  %t6283 = extractvalue { i64, i1 } %t6282, 1
  br i1 %t6283, label %szbad6284, label %szok6285
szbad6284:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6285:
  %t6286 = getelementptr %List, ptr %v6189, i32 0, i32 0
  %t6287 = load i64, ptr %t6286
  %t6288 = call i64 @__niv_idx(i64 %t6287, i64 %t6281, ptr @.s230)
  %t6289 = getelementptr %List, ptr %v6189, i32 0, i32 2
  %t6290 = load ptr, ptr %t6289
  %t6291 = getelementptr i64, ptr %t6290, i64 %t6288
  %t6292 = load i64, ptr %t6291
  %t6294 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6275, i64 %t6292)
  %t6293 = extractvalue { i64, i1 } %t6294, 0
  %t6295 = extractvalue { i64, i1 } %t6294, 1
  br i1 %t6295, label %szbad6296, label %szok6297
szbad6296:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6297:
  store i64 %t6293, ptr %v6298
  call void @__niv_push(ptr %v6198, ptr %v6298, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %cstep6203
cstep6203:
  %t6299 = load i64, ptr %v6199
  %t6300 = add i64 %t6299, 1
  store i64 %t6300, ptr %v6199
  br label %chead6201
cdone6204:
  store i64 16, ptr %v6301
  store i64 64, ptr %v6302
  br label %chead6303
chead6303:
  %t6307 = load i64, ptr %v6301
  %t6308 = load i64, ptr %v6302
  %t6309 = icmp slt i64 %t6307, %t6308
  br i1 %t6309, label %cbody6304, label %cdone6306
cbody6304:
  %t6310 = load i64, ptr %v6301
  %t6312 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6310, i64 15)
  %t6311 = extractvalue { i64, i1 } %t6312, 0
  %t6313 = extractvalue { i64, i1 } %t6312, 1
  br i1 %t6313, label %szbad6314, label %szok6315
szbad6314:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6315:
  %t6316 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6317 = load i64, ptr %t6316
  %t6318 = call i64 @__niv_idx(i64 %t6317, i64 %t6311, ptr @.s231)
  %t6319 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6320 = load ptr, ptr %t6319
  %t6321 = getelementptr i64, ptr %t6320, i64 %t6318
  %t6322 = load i64, ptr %t6321
  %t6323 = call i64 @"nv.h_rotr"(i64 %t6322, i64 7)
  %t6325 = load i64, ptr %v6301
  %t6327 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6325, i64 15)
  %t6326 = extractvalue { i64, i1 } %t6327, 0
  %t6328 = extractvalue { i64, i1 } %t6327, 1
  br i1 %t6328, label %szbad6329, label %szok6330
szbad6329:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6330:
  %t6331 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6332 = load i64, ptr %t6331
  %t6333 = call i64 @__niv_idx(i64 %t6332, i64 %t6326, ptr @.s231)
  %t6334 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6335 = load ptr, ptr %t6334
  %t6336 = getelementptr i64, ptr %t6335, i64 %t6333
  %t6337 = load i64, ptr %t6336
  %t6338 = call i64 @"nv.h_rotr"(i64 %t6337, i64 18)
  %t6324 = xor i64 %t6323, %t6338
  %t6340 = load i64, ptr %v6301
  %t6342 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6340, i64 15)
  %t6341 = extractvalue { i64, i1 } %t6342, 0
  %t6343 = extractvalue { i64, i1 } %t6342, 1
  br i1 %t6343, label %szbad6344, label %szok6345
szbad6344:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6345:
  %t6346 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6347 = load i64, ptr %t6346
  %t6348 = call i64 @__niv_idx(i64 %t6347, i64 %t6341, ptr @.s231)
  %t6349 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6350 = load ptr, ptr %t6349
  %t6351 = getelementptr i64, ptr %t6350, i64 %t6348
  %t6352 = load i64, ptr %t6351
  %t6354 = icmp uge i64 3, 64
  br i1 %t6354, label %szbad6355, label %szok6356
szbad6355:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok6356:
  %t6353 = ashr i64 %t6352, 3
  %t6339 = xor i64 %t6324, %t6353
  store i64 %t6339, ptr %v6357
  %t6358 = load i64, ptr %v6301
  %t6360 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6358, i64 2)
  %t6359 = extractvalue { i64, i1 } %t6360, 0
  %t6361 = extractvalue { i64, i1 } %t6360, 1
  br i1 %t6361, label %szbad6362, label %szok6363
szbad6362:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6363:
  %t6364 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6365 = load i64, ptr %t6364
  %t6366 = call i64 @__niv_idx(i64 %t6365, i64 %t6359, ptr @.s231)
  %t6367 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6368 = load ptr, ptr %t6367
  %t6369 = getelementptr i64, ptr %t6368, i64 %t6366
  %t6370 = load i64, ptr %t6369
  %t6371 = call i64 @"nv.h_rotr"(i64 %t6370, i64 17)
  %t6373 = load i64, ptr %v6301
  %t6375 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6373, i64 2)
  %t6374 = extractvalue { i64, i1 } %t6375, 0
  %t6376 = extractvalue { i64, i1 } %t6375, 1
  br i1 %t6376, label %szbad6377, label %szok6378
szbad6377:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6378:
  %t6379 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6380 = load i64, ptr %t6379
  %t6381 = call i64 @__niv_idx(i64 %t6380, i64 %t6374, ptr @.s231)
  %t6382 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6383 = load ptr, ptr %t6382
  %t6384 = getelementptr i64, ptr %t6383, i64 %t6381
  %t6385 = load i64, ptr %t6384
  %t6386 = call i64 @"nv.h_rotr"(i64 %t6385, i64 19)
  %t6372 = xor i64 %t6371, %t6386
  %t6388 = load i64, ptr %v6301
  %t6390 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6388, i64 2)
  %t6389 = extractvalue { i64, i1 } %t6390, 0
  %t6391 = extractvalue { i64, i1 } %t6390, 1
  br i1 %t6391, label %szbad6392, label %szok6393
szbad6392:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6393:
  %t6394 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6395 = load i64, ptr %t6394
  %t6396 = call i64 @__niv_idx(i64 %t6395, i64 %t6389, ptr @.s231)
  %t6397 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6398 = load ptr, ptr %t6397
  %t6399 = getelementptr i64, ptr %t6398, i64 %t6396
  %t6400 = load i64, ptr %t6399
  %t6402 = icmp uge i64 10, 64
  br i1 %t6402, label %szbad6403, label %szok6404
szbad6403:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok6404:
  %t6401 = ashr i64 %t6400, 10
  %t6387 = xor i64 %t6372, %t6401
  store i64 %t6387, ptr %v6405
  %t6406 = load i64, ptr %v6301
  %t6408 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6406, i64 16)
  %t6407 = extractvalue { i64, i1 } %t6408, 0
  %t6409 = extractvalue { i64, i1 } %t6408, 1
  br i1 %t6409, label %szbad6410, label %szok6411
szbad6410:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6411:
  %t6412 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6413 = load i64, ptr %t6412
  %t6414 = call i64 @__niv_idx(i64 %t6413, i64 %t6407, ptr @.s231)
  %t6415 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6416 = load ptr, ptr %t6415
  %t6417 = getelementptr i64, ptr %t6416, i64 %t6414
  %t6418 = load i64, ptr %t6417
  %t6419 = load i64, ptr %v6357
  %t6420 = call i64 @"nv.h_add"(i64 %t6418, i64 %t6419)
  %t6421 = load i64, ptr %v6301
  %t6423 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t6421, i64 7)
  %t6422 = extractvalue { i64, i1 } %t6423, 0
  %t6424 = extractvalue { i64, i1 } %t6423, 1
  br i1 %t6424, label %szbad6425, label %szok6426
szbad6425:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok6426:
  %t6427 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6428 = load i64, ptr %t6427
  %t6429 = call i64 @__niv_idx(i64 %t6428, i64 %t6422, ptr @.s231)
  %t6430 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6431 = load ptr, ptr %t6430
  %t6432 = getelementptr i64, ptr %t6431, i64 %t6429
  %t6433 = load i64, ptr %t6432
  %t6434 = load i64, ptr %v6405
  %t6435 = call i64 @"nv.h_add"(i64 %t6433, i64 %t6434)
  %t6436 = call i64 @"nv.h_add"(i64 %t6420, i64 %t6435)
  store i64 %t6436, ptr %v6437
  call void @__niv_push(ptr %v6198, ptr %v6437, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %cstep6305
cstep6305:
  %t6438 = load i64, ptr %v6301
  %t6439 = add i64 %t6438, 1
  store i64 %t6439, ptr %v6301
  br label %chead6303
cdone6306:
  %t6440 = load %List, ptr %v6185
  %t6441 = call %List @"clone.List_of_Int"(%List %t6440)
  store %List %t6441, ptr %v6442
  store i64 0, ptr %v6443
  store i64 64, ptr %v6444
  br label %chead6445
chead6445:
  %t6449 = load i64, ptr %v6443
  %t6450 = load i64, ptr %v6444
  %t6451 = icmp slt i64 %t6449, %t6450
  br i1 %t6451, label %cbody6446, label %cdone6448
cbody6446:
  %t6452 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6453 = load i64, ptr %t6452
  %t6454 = call i64 @__niv_idx(i64 %t6453, i64 4, ptr @.s232)
  %t6455 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6456 = load ptr, ptr %t6455
  %t6457 = getelementptr i64, ptr %t6456, i64 %t6454
  %t6458 = load i64, ptr %t6457
  %t6459 = call i64 @"nv.h_rotr"(i64 %t6458, i64 6)
  %t6461 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6462 = load i64, ptr %t6461
  %t6463 = call i64 @__niv_idx(i64 %t6462, i64 4, ptr @.s232)
  %t6464 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6465 = load ptr, ptr %t6464
  %t6466 = getelementptr i64, ptr %t6465, i64 %t6463
  %t6467 = load i64, ptr %t6466
  %t6468 = call i64 @"nv.h_rotr"(i64 %t6467, i64 11)
  %t6460 = xor i64 %t6459, %t6468
  %t6470 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6471 = load i64, ptr %t6470
  %t6472 = call i64 @__niv_idx(i64 %t6471, i64 4, ptr @.s232)
  %t6473 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6474 = load ptr, ptr %t6473
  %t6475 = getelementptr i64, ptr %t6474, i64 %t6472
  %t6476 = load i64, ptr %t6475
  %t6477 = call i64 @"nv.h_rotr"(i64 %t6476, i64 25)
  %t6469 = xor i64 %t6460, %t6477
  store i64 %t6469, ptr %v6478
  %t6479 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6480 = load i64, ptr %t6479
  %t6481 = call i64 @__niv_idx(i64 %t6480, i64 4, ptr @.s232)
  %t6482 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6483 = load ptr, ptr %t6482
  %t6484 = getelementptr i64, ptr %t6483, i64 %t6481
  %t6485 = load i64, ptr %t6484
  %t6487 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6488 = load i64, ptr %t6487
  %t6489 = call i64 @__niv_idx(i64 %t6488, i64 5, ptr @.s232)
  %t6490 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6491 = load ptr, ptr %t6490
  %t6492 = getelementptr i64, ptr %t6491, i64 %t6489
  %t6493 = load i64, ptr %t6492
  %t6486 = and i64 %t6485, %t6493
  %t6495 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6496 = load i64, ptr %t6495
  %t6497 = call i64 @__niv_idx(i64 %t6496, i64 4, ptr @.s232)
  %t6498 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6499 = load ptr, ptr %t6498
  %t6500 = getelementptr i64, ptr %t6499, i64 %t6497
  %t6501 = load i64, ptr %t6500
  %t6502 = call i64 @"nv.h_not"(i64 %t6501)
  %t6504 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6505 = load i64, ptr %t6504
  %t6506 = call i64 @__niv_idx(i64 %t6505, i64 6, ptr @.s232)
  %t6507 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6508 = load ptr, ptr %t6507
  %t6509 = getelementptr i64, ptr %t6508, i64 %t6506
  %t6510 = load i64, ptr %t6509
  %t6503 = and i64 %t6502, %t6510
  %t6494 = xor i64 %t6486, %t6503
  store i64 %t6494, ptr %v6511
  %t6512 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6513 = load i64, ptr %t6512
  %t6514 = call i64 @__niv_idx(i64 %t6513, i64 7, ptr @.s232)
  %t6515 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6516 = load ptr, ptr %t6515
  %t6517 = getelementptr i64, ptr %t6516, i64 %t6514
  %t6518 = load i64, ptr %t6517
  %t6519 = load i64, ptr %v6478
  %t6520 = call i64 @"nv.h_add"(i64 %t6518, i64 %t6519)
  %t6521 = load i64, ptr %v6511
  %t6522 = load i64, ptr %v6443
  %t6523 = getelementptr %List, ptr %v6174, i32 0, i32 0
  %t6524 = load i64, ptr %t6523
  %t6525 = call i64 @__niv_idx(i64 %t6524, i64 %t6522, ptr @.s233)
  %t6526 = getelementptr %List, ptr %v6174, i32 0, i32 2
  %t6527 = load ptr, ptr %t6526
  %t6528 = getelementptr i64, ptr %t6527, i64 %t6525
  %t6529 = load i64, ptr %t6528
  %t6530 = call i64 @"nv.h_add"(i64 %t6521, i64 %t6529)
  %t6531 = call i64 @"nv.h_add"(i64 %t6520, i64 %t6530)
  %t6532 = load i64, ptr %v6443
  %t6533 = getelementptr %List, ptr %v6198, i32 0, i32 0
  %t6534 = load i64, ptr %t6533
  %t6535 = call i64 @__niv_idx(i64 %t6534, i64 %t6532, ptr @.s231)
  %t6536 = getelementptr %List, ptr %v6198, i32 0, i32 2
  %t6537 = load ptr, ptr %t6536
  %t6538 = getelementptr i64, ptr %t6537, i64 %t6535
  %t6539 = load i64, ptr %t6538
  %t6540 = call i64 @"nv.h_add"(i64 %t6531, i64 %t6539)
  store i64 %t6540, ptr %v6541
  %t6542 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6543 = load i64, ptr %t6542
  %t6544 = call i64 @__niv_idx(i64 %t6543, i64 0, ptr @.s232)
  %t6545 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6546 = load ptr, ptr %t6545
  %t6547 = getelementptr i64, ptr %t6546, i64 %t6544
  %t6548 = load i64, ptr %t6547
  %t6549 = call i64 @"nv.h_rotr"(i64 %t6548, i64 2)
  %t6551 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6552 = load i64, ptr %t6551
  %t6553 = call i64 @__niv_idx(i64 %t6552, i64 0, ptr @.s232)
  %t6554 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6555 = load ptr, ptr %t6554
  %t6556 = getelementptr i64, ptr %t6555, i64 %t6553
  %t6557 = load i64, ptr %t6556
  %t6558 = call i64 @"nv.h_rotr"(i64 %t6557, i64 13)
  %t6550 = xor i64 %t6549, %t6558
  %t6560 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6561 = load i64, ptr %t6560
  %t6562 = call i64 @__niv_idx(i64 %t6561, i64 0, ptr @.s232)
  %t6563 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6564 = load ptr, ptr %t6563
  %t6565 = getelementptr i64, ptr %t6564, i64 %t6562
  %t6566 = load i64, ptr %t6565
  %t6567 = call i64 @"nv.h_rotr"(i64 %t6566, i64 22)
  %t6559 = xor i64 %t6550, %t6567
  store i64 %t6559, ptr %v6568
  %t6569 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6570 = load i64, ptr %t6569
  %t6571 = call i64 @__niv_idx(i64 %t6570, i64 0, ptr @.s232)
  %t6572 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6573 = load ptr, ptr %t6572
  %t6574 = getelementptr i64, ptr %t6573, i64 %t6571
  %t6575 = load i64, ptr %t6574
  %t6577 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6578 = load i64, ptr %t6577
  %t6579 = call i64 @__niv_idx(i64 %t6578, i64 1, ptr @.s232)
  %t6580 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6581 = load ptr, ptr %t6580
  %t6582 = getelementptr i64, ptr %t6581, i64 %t6579
  %t6583 = load i64, ptr %t6582
  %t6576 = and i64 %t6575, %t6583
  %t6585 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6586 = load i64, ptr %t6585
  %t6587 = call i64 @__niv_idx(i64 %t6586, i64 0, ptr @.s232)
  %t6588 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6589 = load ptr, ptr %t6588
  %t6590 = getelementptr i64, ptr %t6589, i64 %t6587
  %t6591 = load i64, ptr %t6590
  %t6593 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6594 = load i64, ptr %t6593
  %t6595 = call i64 @__niv_idx(i64 %t6594, i64 2, ptr @.s232)
  %t6596 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6597 = load ptr, ptr %t6596
  %t6598 = getelementptr i64, ptr %t6597, i64 %t6595
  %t6599 = load i64, ptr %t6598
  %t6592 = and i64 %t6591, %t6599
  %t6584 = xor i64 %t6576, %t6592
  %t6601 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6602 = load i64, ptr %t6601
  %t6603 = call i64 @__niv_idx(i64 %t6602, i64 1, ptr @.s232)
  %t6604 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6605 = load ptr, ptr %t6604
  %t6606 = getelementptr i64, ptr %t6605, i64 %t6603
  %t6607 = load i64, ptr %t6606
  %t6609 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6610 = load i64, ptr %t6609
  %t6611 = call i64 @__niv_idx(i64 %t6610, i64 2, ptr @.s232)
  %t6612 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6613 = load ptr, ptr %t6612
  %t6614 = getelementptr i64, ptr %t6613, i64 %t6611
  %t6615 = load i64, ptr %t6614
  %t6608 = and i64 %t6607, %t6615
  %t6600 = xor i64 %t6584, %t6608
  store i64 %t6600, ptr %v6616
  %t6617 = load i64, ptr %v6568
  %t6618 = load i64, ptr %v6616
  %t6619 = call i64 @"nv.h_add"(i64 %t6617, i64 %t6618)
  store i64 %t6619, ptr %v6620
  store %List zeroinitializer, ptr %v6621
  %t6622 = load i64, ptr %v6541
  %t6623 = load i64, ptr %v6620
  %t6624 = call i64 @"nv.h_add"(i64 %t6622, i64 %t6623)
  store i64 %t6624, ptr %v6625
  call void @__niv_push(ptr %v6621, ptr %v6625, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6626 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6627 = load i64, ptr %t6626
  %t6628 = call i64 @__niv_idx(i64 %t6627, i64 0, ptr @.s232)
  %t6629 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6630 = load ptr, ptr %t6629
  %t6631 = getelementptr i64, ptr %t6630, i64 %t6628
  %t6632 = load i64, ptr %t6631
  store i64 %t6632, ptr %v6633
  call void @__niv_push(ptr %v6621, ptr %v6633, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6634 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6635 = load i64, ptr %t6634
  %t6636 = call i64 @__niv_idx(i64 %t6635, i64 1, ptr @.s232)
  %t6637 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6638 = load ptr, ptr %t6637
  %t6639 = getelementptr i64, ptr %t6638, i64 %t6636
  %t6640 = load i64, ptr %t6639
  store i64 %t6640, ptr %v6641
  call void @__niv_push(ptr %v6621, ptr %v6641, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6642 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6643 = load i64, ptr %t6642
  %t6644 = call i64 @__niv_idx(i64 %t6643, i64 2, ptr @.s232)
  %t6645 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6646 = load ptr, ptr %t6645
  %t6647 = getelementptr i64, ptr %t6646, i64 %t6644
  %t6648 = load i64, ptr %t6647
  store i64 %t6648, ptr %v6649
  call void @__niv_push(ptr %v6621, ptr %v6649, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6650 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6651 = load i64, ptr %t6650
  %t6652 = call i64 @__niv_idx(i64 %t6651, i64 3, ptr @.s232)
  %t6653 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6654 = load ptr, ptr %t6653
  %t6655 = getelementptr i64, ptr %t6654, i64 %t6652
  %t6656 = load i64, ptr %t6655
  %t6657 = load i64, ptr %v6541
  %t6658 = call i64 @"nv.h_add"(i64 %t6656, i64 %t6657)
  store i64 %t6658, ptr %v6659
  call void @__niv_push(ptr %v6621, ptr %v6659, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6660 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6661 = load i64, ptr %t6660
  %t6662 = call i64 @__niv_idx(i64 %t6661, i64 4, ptr @.s232)
  %t6663 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6664 = load ptr, ptr %t6663
  %t6665 = getelementptr i64, ptr %t6664, i64 %t6662
  %t6666 = load i64, ptr %t6665
  store i64 %t6666, ptr %v6667
  call void @__niv_push(ptr %v6621, ptr %v6667, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6668 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6669 = load i64, ptr %t6668
  %t6670 = call i64 @__niv_idx(i64 %t6669, i64 5, ptr @.s232)
  %t6671 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6672 = load ptr, ptr %t6671
  %t6673 = getelementptr i64, ptr %t6672, i64 %t6670
  %t6674 = load i64, ptr %t6673
  store i64 %t6674, ptr %v6675
  call void @__niv_push(ptr %v6621, ptr %v6675, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6676 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6677 = load i64, ptr %t6676
  %t6678 = call i64 @__niv_idx(i64 %t6677, i64 6, ptr @.s232)
  %t6679 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6680 = load ptr, ptr %t6679
  %t6681 = getelementptr i64, ptr %t6680, i64 %t6678
  %t6682 = load i64, ptr %t6681
  store i64 %t6682, ptr %v6683
  call void @__niv_push(ptr %v6621, ptr %v6683, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6684 = load %List, ptr %v6621
  store %List %t6684, ptr %v6442
  br label %cstep6447
cstep6447:
  %t6685 = load i64, ptr %v6443
  %t6686 = add i64 %t6685, 1
  store i64 %t6686, ptr %v6443
  br label %chead6445
cdone6448:
  store i64 0, ptr %v6687
  store i64 8, ptr %v6688
  br label %chead6689
chead6689:
  %t6693 = load i64, ptr %v6687
  %t6694 = load i64, ptr %v6688
  %t6695 = icmp slt i64 %t6693, %t6694
  br i1 %t6695, label %cbody6690, label %cdone6692
cbody6690:
  %t6696 = load i64, ptr %v6687
  %t6697 = getelementptr %List, ptr %v6185, i32 0, i32 0
  %t6698 = load i64, ptr %t6697
  %t6699 = call i64 @__niv_idx(i64 %t6698, i64 %t6696, ptr @.s234)
  %t6700 = getelementptr %List, ptr %v6185, i32 0, i32 2
  %t6701 = load ptr, ptr %t6700
  %t6702 = getelementptr i64, ptr %t6701, i64 %t6699
  %t6703 = load i64, ptr %v6687
  %t6704 = getelementptr %List, ptr %v6185, i32 0, i32 0
  %t6705 = load i64, ptr %t6704
  %t6706 = call i64 @__niv_idx(i64 %t6705, i64 %t6703, ptr @.s234)
  %t6707 = getelementptr %List, ptr %v6185, i32 0, i32 2
  %t6708 = load ptr, ptr %t6707
  %t6709 = getelementptr i64, ptr %t6708, i64 %t6706
  %t6710 = load i64, ptr %t6709
  %t6711 = load i64, ptr %v6687
  %t6712 = getelementptr %List, ptr %v6442, i32 0, i32 0
  %t6713 = load i64, ptr %t6712
  %t6714 = call i64 @__niv_idx(i64 %t6713, i64 %t6711, ptr @.s232)
  %t6715 = getelementptr %List, ptr %v6442, i32 0, i32 2
  %t6716 = load ptr, ptr %t6715
  %t6717 = getelementptr i64, ptr %t6716, i64 %t6714
  %t6718 = load i64, ptr %t6717
  %t6719 = call i64 @"nv.h_add"(i64 %t6710, i64 %t6718)
  store i64 %t6719, ptr %t6702
  br label %cstep6691
cstep6691:
  %t6720 = load i64, ptr %v6687
  %t6721 = add i64 %t6720, 1
  store i64 %t6721, ptr %v6687
  br label %chead6689
cdone6692:
  %t6722 = load i64, ptr %v6190
  %t6724 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6722, i64 64)
  %t6723 = extractvalue { i64, i1 } %t6724, 0
  %t6725 = extractvalue { i64, i1 } %t6724, 1
  br i1 %t6725, label %szbad6726, label %szok6727
szbad6726:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6727:
  store i64 %t6723, ptr %v6190
  br label %head6191
done6193:
  store %List zeroinitializer, ptr %v6728
  store i64 0, ptr %v6729
  store i64 8, ptr %v6730
  br label %chead6731
chead6731:
  %t6735 = load i64, ptr %v6729
  %t6736 = load i64, ptr %v6730
  %t6737 = icmp slt i64 %t6735, %t6736
  br i1 %t6737, label %cbody6732, label %cdone6734
cbody6732:
  %t6738 = load i64, ptr %v6729
  %t6739 = getelementptr %List, ptr %v6185, i32 0, i32 0
  %t6740 = load i64, ptr %t6739
  %t6741 = call i64 @__niv_idx(i64 %t6740, i64 %t6738, ptr @.s234)
  %t6742 = getelementptr %List, ptr %v6185, i32 0, i32 2
  %t6743 = load ptr, ptr %t6742
  %t6744 = getelementptr i64, ptr %t6743, i64 %t6741
  %t6745 = load i64, ptr %t6744
  %t6746 = call ptr @"nv.h_hex8"(i64 %t6745)
  store ptr %t6746, ptr %v6747
  call void @__niv_push(ptr %v6728, ptr %v6747, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep6733
cstep6733:
  %t6748 = load i64, ptr %v6729
  %t6749 = add i64 %t6748, 1
  store i64 %t6749, ptr %v6729
  br label %chead6731
cdone6734:
  %t6750 = load %List, ptr %v6728
  %t6751 = call ptr @"join.String"(%List %t6750, ptr @.s2)
  ret ptr %t6751
}
define ptr @"nv.hash_md5"(ptr %a0) {
entry:
  %v6752 = alloca ptr
  %v6753 = alloca %List
  %v6754 = alloca i64
  %v6755 = alloca i64
  %v6756 = alloca i64
  %v6757 = alloca i64
  %v6758 = alloca i64
  %v6759 = alloca i64
  %v6760 = alloca i64
  %v6761 = alloca i64
  %v6762 = alloca i64
  %v6763 = alloca i64
  %v6764 = alloca i64
  %v6765 = alloca i64
  %v6766 = alloca i64
  %v6767 = alloca i64
  %v6768 = alloca i64
  %v6769 = alloca i64
  %v6770 = alloca i64
  %v6771 = alloca i64
  %v6772 = alloca i64
  %v6773 = alloca i64
  %v6774 = alloca i64
  %v6775 = alloca i64
  %v6776 = alloca i64
  %v6777 = alloca i64
  %v6778 = alloca i64
  %v6779 = alloca i64
  %v6780 = alloca i64
  %v6781 = alloca i64
  %v6782 = alloca i64
  %v6783 = alloca i64
  %v6784 = alloca i64
  %v6785 = alloca i64
  %v6786 = alloca i64
  %v6787 = alloca i64
  %v6788 = alloca i64
  %v6789 = alloca i64
  %v6790 = alloca i64
  %v6791 = alloca i64
  %v6792 = alloca i64
  %v6793 = alloca i64
  %v6794 = alloca i64
  %v6795 = alloca i64
  %v6796 = alloca i64
  %v6797 = alloca i64
  %v6798 = alloca i64
  %v6799 = alloca i64
  %v6800 = alloca i64
  %v6801 = alloca i64
  %v6802 = alloca i64
  %v6803 = alloca i64
  %v6804 = alloca i64
  %v6805 = alloca i64
  %v6806 = alloca i64
  %v6807 = alloca i64
  %v6808 = alloca i64
  %v6809 = alloca i64
  %v6810 = alloca i64
  %v6811 = alloca i64
  %v6812 = alloca i64
  %v6813 = alloca i64
  %v6814 = alloca i64
  %v6815 = alloca i64
  %v6816 = alloca i64
  %v6817 = alloca i64
  %v6819 = alloca %List
  %v6820 = alloca %List
  %v6821 = alloca i64
  %v6822 = alloca i64
  %v6823 = alloca i64
  %v6824 = alloca i64
  %v6825 = alloca i64
  %v6826 = alloca i64
  %v6827 = alloca i64
  %v6828 = alloca i64
  %v6829 = alloca i64
  %v6830 = alloca i64
  %v6831 = alloca i64
  %v6832 = alloca i64
  %v6833 = alloca i64
  %v6834 = alloca i64
  %v6835 = alloca i64
  %v6836 = alloca i64
  %v6837 = alloca i64
  %v6838 = alloca i64
  %v6839 = alloca i64
  %v6840 = alloca i64
  %v6841 = alloca i64
  %v6842 = alloca i64
  %v6843 = alloca i64
  %v6844 = alloca i64
  %v6845 = alloca i64
  %v6846 = alloca i64
  %v6847 = alloca i64
  %v6848 = alloca i64
  %v6849 = alloca i64
  %v6850 = alloca i64
  %v6851 = alloca i64
  %v6852 = alloca i64
  %v6853 = alloca i64
  %v6854 = alloca i64
  %v6855 = alloca i64
  %v6856 = alloca i64
  %v6857 = alloca i64
  %v6858 = alloca i64
  %v6859 = alloca i64
  %v6860 = alloca i64
  %v6861 = alloca i64
  %v6862 = alloca i64
  %v6863 = alloca i64
  %v6864 = alloca i64
  %v6865 = alloca i64
  %v6866 = alloca i64
  %v6867 = alloca i64
  %v6868 = alloca i64
  %v6869 = alloca i64
  %v6870 = alloca i64
  %v6871 = alloca i64
  %v6872 = alloca i64
  %v6873 = alloca i64
  %v6874 = alloca i64
  %v6875 = alloca i64
  %v6876 = alloca i64
  %v6877 = alloca i64
  %v6878 = alloca i64
  %v6879 = alloca i64
  %v6880 = alloca i64
  %v6881 = alloca i64
  %v6882 = alloca i64
  %v6883 = alloca i64
  %v6884 = alloca i64
  %v6886 = alloca %List
  %v6887 = alloca i64
  %v6888 = alloca i64
  %v6889 = alloca i64
  %v6890 = alloca i64
  %v6894 = alloca %List
  %v6895 = alloca i64
  %v6903 = alloca %List
  %v6904 = alloca i64
  %v6905 = alloca i64
  %v6925 = alloca i64
  %v7003 = alloca i64
  %v7007 = alloca i64
  %v7010 = alloca i64
  %v7012 = alloca i64
  %v7013 = alloca i64
  %v7014 = alloca i64
  %v7022 = alloca i64
  %v7023 = alloca i64
  %v7126 = alloca i64
  %v7162 = alloca %List
  %v7163 = alloca %List
  %v7165 = alloca i64
  %v7167 = alloca i64
  %v7169 = alloca i64
  %v7171 = alloca i64
  %v7175 = alloca i64
  %v7184 = alloca i64
  %v7185 = alloca i64
  %v7186 = alloca i64
  %v7207 = alloca ptr
  store ptr %a0, ptr %v6752
  br label %start
start:
  store %List zeroinitializer, ptr %v6753
  store i64 7, ptr %v6754
  call void @__niv_push(ptr %v6753, ptr %v6754, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 12, ptr %v6755
  call void @__niv_push(ptr %v6753, ptr %v6755, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 17, ptr %v6756
  call void @__niv_push(ptr %v6753, ptr %v6756, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 22, ptr %v6757
  call void @__niv_push(ptr %v6753, ptr %v6757, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 7, ptr %v6758
  call void @__niv_push(ptr %v6753, ptr %v6758, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 12, ptr %v6759
  call void @__niv_push(ptr %v6753, ptr %v6759, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 17, ptr %v6760
  call void @__niv_push(ptr %v6753, ptr %v6760, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 22, ptr %v6761
  call void @__niv_push(ptr %v6753, ptr %v6761, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 7, ptr %v6762
  call void @__niv_push(ptr %v6753, ptr %v6762, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 12, ptr %v6763
  call void @__niv_push(ptr %v6753, ptr %v6763, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 17, ptr %v6764
  call void @__niv_push(ptr %v6753, ptr %v6764, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 22, ptr %v6765
  call void @__niv_push(ptr %v6753, ptr %v6765, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 7, ptr %v6766
  call void @__niv_push(ptr %v6753, ptr %v6766, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 12, ptr %v6767
  call void @__niv_push(ptr %v6753, ptr %v6767, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 17, ptr %v6768
  call void @__niv_push(ptr %v6753, ptr %v6768, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 22, ptr %v6769
  call void @__niv_push(ptr %v6753, ptr %v6769, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 5, ptr %v6770
  call void @__niv_push(ptr %v6753, ptr %v6770, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v6771
  call void @__niv_push(ptr %v6753, ptr %v6771, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 14, ptr %v6772
  call void @__niv_push(ptr %v6753, ptr %v6772, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 20, ptr %v6773
  call void @__niv_push(ptr %v6753, ptr %v6773, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 5, ptr %v6774
  call void @__niv_push(ptr %v6753, ptr %v6774, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v6775
  call void @__niv_push(ptr %v6753, ptr %v6775, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 14, ptr %v6776
  call void @__niv_push(ptr %v6753, ptr %v6776, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 20, ptr %v6777
  call void @__niv_push(ptr %v6753, ptr %v6777, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 5, ptr %v6778
  call void @__niv_push(ptr %v6753, ptr %v6778, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v6779
  call void @__niv_push(ptr %v6753, ptr %v6779, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 14, ptr %v6780
  call void @__niv_push(ptr %v6753, ptr %v6780, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 20, ptr %v6781
  call void @__niv_push(ptr %v6753, ptr %v6781, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 5, ptr %v6782
  call void @__niv_push(ptr %v6753, ptr %v6782, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v6783
  call void @__niv_push(ptr %v6753, ptr %v6783, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 14, ptr %v6784
  call void @__niv_push(ptr %v6753, ptr %v6784, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 20, ptr %v6785
  call void @__niv_push(ptr %v6753, ptr %v6785, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4, ptr %v6786
  call void @__niv_push(ptr %v6753, ptr %v6786, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 11, ptr %v6787
  call void @__niv_push(ptr %v6753, ptr %v6787, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 16, ptr %v6788
  call void @__niv_push(ptr %v6753, ptr %v6788, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 23, ptr %v6789
  call void @__niv_push(ptr %v6753, ptr %v6789, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4, ptr %v6790
  call void @__niv_push(ptr %v6753, ptr %v6790, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 11, ptr %v6791
  call void @__niv_push(ptr %v6753, ptr %v6791, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 16, ptr %v6792
  call void @__niv_push(ptr %v6753, ptr %v6792, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 23, ptr %v6793
  call void @__niv_push(ptr %v6753, ptr %v6793, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4, ptr %v6794
  call void @__niv_push(ptr %v6753, ptr %v6794, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 11, ptr %v6795
  call void @__niv_push(ptr %v6753, ptr %v6795, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 16, ptr %v6796
  call void @__niv_push(ptr %v6753, ptr %v6796, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 23, ptr %v6797
  call void @__niv_push(ptr %v6753, ptr %v6797, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4, ptr %v6798
  call void @__niv_push(ptr %v6753, ptr %v6798, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 11, ptr %v6799
  call void @__niv_push(ptr %v6753, ptr %v6799, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 16, ptr %v6800
  call void @__niv_push(ptr %v6753, ptr %v6800, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 23, ptr %v6801
  call void @__niv_push(ptr %v6753, ptr %v6801, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 6, ptr %v6802
  call void @__niv_push(ptr %v6753, ptr %v6802, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v6803
  call void @__niv_push(ptr %v6753, ptr %v6803, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 15, ptr %v6804
  call void @__niv_push(ptr %v6753, ptr %v6804, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 21, ptr %v6805
  call void @__niv_push(ptr %v6753, ptr %v6805, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 6, ptr %v6806
  call void @__niv_push(ptr %v6753, ptr %v6806, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v6807
  call void @__niv_push(ptr %v6753, ptr %v6807, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 15, ptr %v6808
  call void @__niv_push(ptr %v6753, ptr %v6808, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 21, ptr %v6809
  call void @__niv_push(ptr %v6753, ptr %v6809, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 6, ptr %v6810
  call void @__niv_push(ptr %v6753, ptr %v6810, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v6811
  call void @__niv_push(ptr %v6753, ptr %v6811, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 15, ptr %v6812
  call void @__niv_push(ptr %v6753, ptr %v6812, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 21, ptr %v6813
  call void @__niv_push(ptr %v6753, ptr %v6813, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 6, ptr %v6814
  call void @__niv_push(ptr %v6753, ptr %v6814, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v6815
  call void @__niv_push(ptr %v6753, ptr %v6815, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 15, ptr %v6816
  call void @__niv_push(ptr %v6753, ptr %v6816, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 21, ptr %v6817
  call void @__niv_push(ptr %v6753, ptr %v6817, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6818 = load %List, ptr %v6753
  store %List %t6818, ptr %v6819
  store %List zeroinitializer, ptr %v6820
  store i64 3614090360, ptr %v6821
  call void @__niv_push(ptr %v6820, ptr %v6821, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3905402710, ptr %v6822
  call void @__niv_push(ptr %v6820, ptr %v6822, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 606105819, ptr %v6823
  call void @__niv_push(ptr %v6820, ptr %v6823, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3250441966, ptr %v6824
  call void @__niv_push(ptr %v6820, ptr %v6824, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4118548399, ptr %v6825
  call void @__niv_push(ptr %v6820, ptr %v6825, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1200080426, ptr %v6826
  call void @__niv_push(ptr %v6820, ptr %v6826, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2821735955, ptr %v6827
  call void @__niv_push(ptr %v6820, ptr %v6827, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4249261313, ptr %v6828
  call void @__niv_push(ptr %v6820, ptr %v6828, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1770035416, ptr %v6829
  call void @__niv_push(ptr %v6820, ptr %v6829, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2336552879, ptr %v6830
  call void @__niv_push(ptr %v6820, ptr %v6830, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4294925233, ptr %v6831
  call void @__niv_push(ptr %v6820, ptr %v6831, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2304563134, ptr %v6832
  call void @__niv_push(ptr %v6820, ptr %v6832, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1804603682, ptr %v6833
  call void @__niv_push(ptr %v6820, ptr %v6833, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4254626195, ptr %v6834
  call void @__niv_push(ptr %v6820, ptr %v6834, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2792965006, ptr %v6835
  call void @__niv_push(ptr %v6820, ptr %v6835, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1236535329, ptr %v6836
  call void @__niv_push(ptr %v6820, ptr %v6836, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4129170786, ptr %v6837
  call void @__niv_push(ptr %v6820, ptr %v6837, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3225465664, ptr %v6838
  call void @__niv_push(ptr %v6820, ptr %v6838, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 643717713, ptr %v6839
  call void @__niv_push(ptr %v6820, ptr %v6839, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3921069994, ptr %v6840
  call void @__niv_push(ptr %v6820, ptr %v6840, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3593408605, ptr %v6841
  call void @__niv_push(ptr %v6820, ptr %v6841, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 38016083, ptr %v6842
  call void @__niv_push(ptr %v6820, ptr %v6842, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3634488961, ptr %v6843
  call void @__niv_push(ptr %v6820, ptr %v6843, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3889429448, ptr %v6844
  call void @__niv_push(ptr %v6820, ptr %v6844, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 568446438, ptr %v6845
  call void @__niv_push(ptr %v6820, ptr %v6845, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3275163606, ptr %v6846
  call void @__niv_push(ptr %v6820, ptr %v6846, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4107603335, ptr %v6847
  call void @__niv_push(ptr %v6820, ptr %v6847, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1163531501, ptr %v6848
  call void @__niv_push(ptr %v6820, ptr %v6848, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2850285829, ptr %v6849
  call void @__niv_push(ptr %v6820, ptr %v6849, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4243563512, ptr %v6850
  call void @__niv_push(ptr %v6820, ptr %v6850, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1735328473, ptr %v6851
  call void @__niv_push(ptr %v6820, ptr %v6851, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2368359562, ptr %v6852
  call void @__niv_push(ptr %v6820, ptr %v6852, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4294588738, ptr %v6853
  call void @__niv_push(ptr %v6820, ptr %v6853, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2272392833, ptr %v6854
  call void @__niv_push(ptr %v6820, ptr %v6854, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1839030562, ptr %v6855
  call void @__niv_push(ptr %v6820, ptr %v6855, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4259657740, ptr %v6856
  call void @__niv_push(ptr %v6820, ptr %v6856, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2763975236, ptr %v6857
  call void @__niv_push(ptr %v6820, ptr %v6857, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1272893353, ptr %v6858
  call void @__niv_push(ptr %v6820, ptr %v6858, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4139469664, ptr %v6859
  call void @__niv_push(ptr %v6820, ptr %v6859, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3200236656, ptr %v6860
  call void @__niv_push(ptr %v6820, ptr %v6860, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 681279174, ptr %v6861
  call void @__niv_push(ptr %v6820, ptr %v6861, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3936430074, ptr %v6862
  call void @__niv_push(ptr %v6820, ptr %v6862, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3572445317, ptr %v6863
  call void @__niv_push(ptr %v6820, ptr %v6863, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 76029189, ptr %v6864
  call void @__niv_push(ptr %v6820, ptr %v6864, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3654602809, ptr %v6865
  call void @__niv_push(ptr %v6820, ptr %v6865, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3873151461, ptr %v6866
  call void @__niv_push(ptr %v6820, ptr %v6866, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 530742520, ptr %v6867
  call void @__niv_push(ptr %v6820, ptr %v6867, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3299628645, ptr %v6868
  call void @__niv_push(ptr %v6820, ptr %v6868, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4096336452, ptr %v6869
  call void @__niv_push(ptr %v6820, ptr %v6869, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1126891415, ptr %v6870
  call void @__niv_push(ptr %v6820, ptr %v6870, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2878612391, ptr %v6871
  call void @__niv_push(ptr %v6820, ptr %v6871, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4237533241, ptr %v6872
  call void @__niv_push(ptr %v6820, ptr %v6872, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1700485571, ptr %v6873
  call void @__niv_push(ptr %v6820, ptr %v6873, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2399980690, ptr %v6874
  call void @__niv_push(ptr %v6820, ptr %v6874, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4293915773, ptr %v6875
  call void @__niv_push(ptr %v6820, ptr %v6875, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2240044497, ptr %v6876
  call void @__niv_push(ptr %v6820, ptr %v6876, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1873313359, ptr %v6877
  call void @__niv_push(ptr %v6820, ptr %v6877, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4264355552, ptr %v6878
  call void @__niv_push(ptr %v6820, ptr %v6878, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 2734768916, ptr %v6879
  call void @__niv_push(ptr %v6820, ptr %v6879, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 1309151649, ptr %v6880
  call void @__niv_push(ptr %v6820, ptr %v6880, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 4149444226, ptr %v6881
  call void @__niv_push(ptr %v6820, ptr %v6881, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3174756917, ptr %v6882
  call void @__niv_push(ptr %v6820, ptr %v6882, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 718787259, ptr %v6883
  call void @__niv_push(ptr %v6820, ptr %v6883, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 3951481745, ptr %v6884
  call void @__niv_push(ptr %v6820, ptr %v6884, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t6885 = load %List, ptr %v6820
  store %List %t6885, ptr %v6886
  store i64 1732584193, ptr %v6887
  store i64 4023233417, ptr %v6888
  store i64 2562383102, ptr %v6889
  store i64 271733878, ptr %v6890
  %t6891 = load ptr, ptr %v6752
  %t6892 = call %List @"nv.h_bytes"(ptr %t6891)
  %t6893 = call %List @"nv.h_pad"(%List %t6892, i1 false)
  store %List %t6893, ptr %v6894
  store i64 0, ptr %v6895
  br label %head6896
head6896:
  %t6899 = load i64, ptr %v6895
  %t6900 = load %List, ptr %v6894
  %t6901 = extractvalue %List %t6900, 0
  %t6902 = icmp slt i64 %t6899, %t6901
  br i1 %t6902, label %body6897, label %done6898
body6897:
  store %List zeroinitializer, ptr %v6903
  store i64 0, ptr %v6904
  store i64 16, ptr %v6905
  br label %chead6906
chead6906:
  %t6910 = load i64, ptr %v6904
  %t6911 = load i64, ptr %v6905
  %t6912 = icmp slt i64 %t6910, %t6911
  br i1 %t6912, label %cbody6907, label %cdone6909
cbody6907:
  %t6913 = load i64, ptr %v6895
  %t6914 = load i64, ptr %v6904
  %t6916 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 4, i64 %t6914)
  %t6915 = extractvalue { i64, i1 } %t6916, 0
  %t6917 = extractvalue { i64, i1 } %t6916, 1
  br i1 %t6917, label %szbad6918, label %szok6919
szbad6918:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6919:
  %t6921 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6913, i64 %t6915)
  %t6920 = extractvalue { i64, i1 } %t6921, 0
  %t6922 = extractvalue { i64, i1 } %t6921, 1
  br i1 %t6922, label %szbad6923, label %szok6924
szbad6923:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6924:
  store i64 %t6920, ptr %v6925
  %t6926 = load i64, ptr %v6925
  %t6927 = getelementptr %List, ptr %v6894, i32 0, i32 0
  %t6928 = load i64, ptr %t6927
  %t6929 = call i64 @__niv_idx(i64 %t6928, i64 %t6926, ptr @.s230)
  %t6930 = getelementptr %List, ptr %v6894, i32 0, i32 2
  %t6931 = load ptr, ptr %t6930
  %t6932 = getelementptr i64, ptr %t6931, i64 %t6929
  %t6933 = load i64, ptr %t6932
  %t6934 = load i64, ptr %v6925
  %t6936 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6934, i64 1)
  %t6935 = extractvalue { i64, i1 } %t6936, 0
  %t6937 = extractvalue { i64, i1 } %t6936, 1
  br i1 %t6937, label %szbad6938, label %szok6939
szbad6938:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6939:
  %t6940 = getelementptr %List, ptr %v6894, i32 0, i32 0
  %t6941 = load i64, ptr %t6940
  %t6942 = call i64 @__niv_idx(i64 %t6941, i64 %t6935, ptr @.s230)
  %t6943 = getelementptr %List, ptr %v6894, i32 0, i32 2
  %t6944 = load ptr, ptr %t6943
  %t6945 = getelementptr i64, ptr %t6944, i64 %t6942
  %t6946 = load i64, ptr %t6945
  %t6948 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6946, i64 256)
  %t6947 = extractvalue { i64, i1 } %t6948, 0
  %t6949 = extractvalue { i64, i1 } %t6948, 1
  br i1 %t6949, label %szbad6950, label %szok6951
szbad6950:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6951:
  %t6953 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6933, i64 %t6947)
  %t6952 = extractvalue { i64, i1 } %t6953, 0
  %t6954 = extractvalue { i64, i1 } %t6953, 1
  br i1 %t6954, label %szbad6955, label %szok6956
szbad6955:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6956:
  %t6957 = load i64, ptr %v6925
  %t6959 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6957, i64 2)
  %t6958 = extractvalue { i64, i1 } %t6959, 0
  %t6960 = extractvalue { i64, i1 } %t6959, 1
  br i1 %t6960, label %szbad6961, label %szok6962
szbad6961:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6962:
  %t6963 = getelementptr %List, ptr %v6894, i32 0, i32 0
  %t6964 = load i64, ptr %t6963
  %t6965 = call i64 @__niv_idx(i64 %t6964, i64 %t6958, ptr @.s230)
  %t6966 = getelementptr %List, ptr %v6894, i32 0, i32 2
  %t6967 = load ptr, ptr %t6966
  %t6968 = getelementptr i64, ptr %t6967, i64 %t6965
  %t6969 = load i64, ptr %t6968
  %t6971 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6969, i64 65536)
  %t6970 = extractvalue { i64, i1 } %t6971, 0
  %t6972 = extractvalue { i64, i1 } %t6971, 1
  br i1 %t6972, label %szbad6973, label %szok6974
szbad6973:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6974:
  %t6976 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6952, i64 %t6970)
  %t6975 = extractvalue { i64, i1 } %t6976, 0
  %t6977 = extractvalue { i64, i1 } %t6976, 1
  br i1 %t6977, label %szbad6978, label %szok6979
szbad6978:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6979:
  %t6980 = load i64, ptr %v6925
  %t6982 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6980, i64 3)
  %t6981 = extractvalue { i64, i1 } %t6982, 0
  %t6983 = extractvalue { i64, i1 } %t6982, 1
  br i1 %t6983, label %szbad6984, label %szok6985
szbad6984:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok6985:
  %t6986 = getelementptr %List, ptr %v6894, i32 0, i32 0
  %t6987 = load i64, ptr %t6986
  %t6988 = call i64 @__niv_idx(i64 %t6987, i64 %t6981, ptr @.s230)
  %t6989 = getelementptr %List, ptr %v6894, i32 0, i32 2
  %t6990 = load ptr, ptr %t6989
  %t6991 = getelementptr i64, ptr %t6990, i64 %t6988
  %t6992 = load i64, ptr %t6991
  %t6994 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t6992, i64 16777216)
  %t6993 = extractvalue { i64, i1 } %t6994, 0
  %t6995 = extractvalue { i64, i1 } %t6994, 1
  br i1 %t6995, label %szbad6996, label %szok6997
szbad6996:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok6997:
  %t6999 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t6975, i64 %t6993)
  %t6998 = extractvalue { i64, i1 } %t6999, 0
  %t7000 = extractvalue { i64, i1 } %t6999, 1
  br i1 %t7000, label %szbad7001, label %szok7002
szbad7001:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7002:
  store i64 %t6998, ptr %v7003
  call void @__niv_push(ptr %v6903, ptr %v7003, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %cstep6908
cstep6908:
  %t7004 = load i64, ptr %v6904
  %t7005 = add i64 %t7004, 1
  store i64 %t7005, ptr %v6904
  br label %chead6906
cdone6909:
  %t7006 = load i64, ptr %v6887
  store i64 %t7006, ptr %v7007
  %t7008 = load i64, ptr %v6888
  store i64 %t7008, ptr %v6925
  %t7009 = load i64, ptr %v6889
  store i64 %t7009, ptr %v7010
  %t7011 = load i64, ptr %v6890
  store i64 %t7011, ptr %v7012
  store i64 0, ptr %v7013
  store i64 64, ptr %v7014
  br label %chead7015
chead7015:
  %t7019 = load i64, ptr %v7013
  %t7020 = load i64, ptr %v7014
  %t7021 = icmp slt i64 %t7019, %t7020
  br i1 %t7021, label %cbody7016, label %cdone7018
cbody7016:
  store i64 0, ptr %v7022
  store i64 0, ptr %v7023
  %t7025 = load i64, ptr %v7013
  %t7026 = icmp slt i64 %t7025, 16
  br i1 %t7026, label %then7027, label %else7028
then7027:
  %t7029 = load i64, ptr %v6925
  %t7031 = load i64, ptr %v7010
  %t7030 = and i64 %t7029, %t7031
  %t7033 = load i64, ptr %v6925
  %t7034 = call i64 @"nv.h_not"(i64 %t7033)
  %t7036 = load i64, ptr %v7012
  %t7035 = and i64 %t7034, %t7036
  %t7032 = or i64 %t7030, %t7035
  store i64 %t7032, ptr %v7022
  %t7037 = load i64, ptr %v7013
  store i64 %t7037, ptr %v7023
  br label %endif7024
else7028:
  %t7038 = load i64, ptr %v7013
  %t7039 = icmp slt i64 %t7038, 32
  br i1 %t7039, label %then7040, label %else7041
then7040:
  %t7042 = load i64, ptr %v7012
  %t7044 = load i64, ptr %v6925
  %t7043 = and i64 %t7042, %t7044
  %t7046 = load i64, ptr %v7012
  %t7047 = call i64 @"nv.h_not"(i64 %t7046)
  %t7049 = load i64, ptr %v7010
  %t7048 = and i64 %t7047, %t7049
  %t7045 = or i64 %t7043, %t7048
  store i64 %t7045, ptr %v7022
  %t7050 = load i64, ptr %v7013
  %t7052 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 5, i64 %t7050)
  %t7051 = extractvalue { i64, i1 } %t7052, 0
  %t7053 = extractvalue { i64, i1 } %t7052, 1
  br i1 %t7053, label %szbad7054, label %szok7055
szbad7054:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7055:
  %t7057 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7051, i64 1)
  %t7056 = extractvalue { i64, i1 } %t7057, 0
  %t7058 = extractvalue { i64, i1 } %t7057, 1
  br i1 %t7058, label %szbad7059, label %szok7060
szbad7059:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7060:
  %t7062 = icmp eq i64 16, 0
  br i1 %t7062, label %div07063, label %divok7064
div07063:
  call void @__niv_div0()
  unreachable
divok7064:
  %t7061 = srem i64 %t7056, 16
  store i64 %t7061, ptr %v7023
  br label %endif7024
else7041:
  %t7065 = load i64, ptr %v7013
  %t7066 = icmp slt i64 %t7065, 48
  br i1 %t7066, label %then7067, label %else7068
then7067:
  %t7069 = load i64, ptr %v6925
  %t7071 = load i64, ptr %v7010
  %t7070 = xor i64 %t7069, %t7071
  %t7073 = load i64, ptr %v7012
  %t7072 = xor i64 %t7070, %t7073
  store i64 %t7072, ptr %v7022
  %t7074 = load i64, ptr %v7013
  %t7076 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 3, i64 %t7074)
  %t7075 = extractvalue { i64, i1 } %t7076, 0
  %t7077 = extractvalue { i64, i1 } %t7076, 1
  br i1 %t7077, label %szbad7078, label %szok7079
szbad7078:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7079:
  %t7081 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7075, i64 5)
  %t7080 = extractvalue { i64, i1 } %t7081, 0
  %t7082 = extractvalue { i64, i1 } %t7081, 1
  br i1 %t7082, label %szbad7083, label %szok7084
szbad7083:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7084:
  %t7086 = icmp eq i64 16, 0
  br i1 %t7086, label %div07087, label %divok7088
div07087:
  call void @__niv_div0()
  unreachable
divok7088:
  %t7085 = srem i64 %t7080, 16
  store i64 %t7085, ptr %v7023
  br label %endif7024
else7068:
  %t7089 = load i64, ptr %v7010
  %t7091 = load i64, ptr %v6925
  %t7093 = load i64, ptr %v7012
  %t7094 = call i64 @"nv.h_not"(i64 %t7093)
  %t7092 = or i64 %t7091, %t7094
  %t7090 = xor i64 %t7089, %t7092
  store i64 %t7090, ptr %v7022
  %t7095 = load i64, ptr %v7013
  %t7097 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 7, i64 %t7095)
  %t7096 = extractvalue { i64, i1 } %t7097, 0
  %t7098 = extractvalue { i64, i1 } %t7097, 1
  br i1 %t7098, label %szbad7099, label %szok7100
szbad7099:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7100:
  %t7102 = icmp eq i64 16, 0
  br i1 %t7102, label %div07103, label %divok7104
div07103:
  call void @__niv_div0()
  unreachable
divok7104:
  %t7101 = srem i64 %t7096, 16
  store i64 %t7101, ptr %v7023
  br label %endif7024
endif7024:
  %t7105 = load i64, ptr %v7022
  %t7106 = load i64, ptr %v7007
  %t7107 = call i64 @"nv.h_add"(i64 %t7105, i64 %t7106)
  %t7108 = load i64, ptr %v7013
  %t7109 = getelementptr %List, ptr %v6886, i32 0, i32 0
  %t7110 = load i64, ptr %t7109
  %t7111 = call i64 @__niv_idx(i64 %t7110, i64 %t7108, ptr @.s233)
  %t7112 = getelementptr %List, ptr %v6886, i32 0, i32 2
  %t7113 = load ptr, ptr %t7112
  %t7114 = getelementptr i64, ptr %t7113, i64 %t7111
  %t7115 = load i64, ptr %t7114
  %t7116 = load i64, ptr %v7023
  %t7117 = getelementptr %List, ptr %v6903, i32 0, i32 0
  %t7118 = load i64, ptr %t7117
  %t7119 = call i64 @__niv_idx(i64 %t7118, i64 %t7116, ptr @.s231)
  %t7120 = getelementptr %List, ptr %v6903, i32 0, i32 2
  %t7121 = load ptr, ptr %t7120
  %t7122 = getelementptr i64, ptr %t7121, i64 %t7119
  %t7123 = load i64, ptr %t7122
  %t7124 = call i64 @"nv.h_add"(i64 %t7115, i64 %t7123)
  %t7125 = call i64 @"nv.h_add"(i64 %t7107, i64 %t7124)
  store i64 %t7125, ptr %v7126
  %t7127 = load i64, ptr %v7012
  store i64 %t7127, ptr %v7007
  %t7128 = load i64, ptr %v7010
  store i64 %t7128, ptr %v7012
  %t7129 = load i64, ptr %v6925
  store i64 %t7129, ptr %v7010
  %t7130 = load i64, ptr %v6925
  %t7131 = load i64, ptr %v7126
  %t7132 = load i64, ptr %v7013
  %t7133 = getelementptr %List, ptr %v6819, i32 0, i32 0
  %t7134 = load i64, ptr %t7133
  %t7135 = call i64 @__niv_idx(i64 %t7134, i64 %t7132, ptr @.s235)
  %t7136 = getelementptr %List, ptr %v6819, i32 0, i32 2
  %t7137 = load ptr, ptr %t7136
  %t7138 = getelementptr i64, ptr %t7137, i64 %t7135
  %t7139 = load i64, ptr %t7138
  %t7140 = call i64 @"nv.h_rotl"(i64 %t7131, i64 %t7139)
  %t7141 = call i64 @"nv.h_add"(i64 %t7130, i64 %t7140)
  store i64 %t7141, ptr %v6925
  br label %cstep7017
cstep7017:
  %t7142 = load i64, ptr %v7013
  %t7143 = add i64 %t7142, 1
  store i64 %t7143, ptr %v7013
  br label %chead7015
cdone7018:
  %t7144 = load i64, ptr %v6887
  %t7145 = load i64, ptr %v7007
  %t7146 = call i64 @"nv.h_add"(i64 %t7144, i64 %t7145)
  store i64 %t7146, ptr %v6887
  %t7147 = load i64, ptr %v6888
  %t7148 = load i64, ptr %v6925
  %t7149 = call i64 @"nv.h_add"(i64 %t7147, i64 %t7148)
  store i64 %t7149, ptr %v6888
  %t7150 = load i64, ptr %v6889
  %t7151 = load i64, ptr %v7010
  %t7152 = call i64 @"nv.h_add"(i64 %t7150, i64 %t7151)
  store i64 %t7152, ptr %v6889
  %t7153 = load i64, ptr %v6890
  %t7154 = load i64, ptr %v7012
  %t7155 = call i64 @"nv.h_add"(i64 %t7153, i64 %t7154)
  store i64 %t7155, ptr %v6890
  %t7156 = load i64, ptr %v6895
  %t7158 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7156, i64 64)
  %t7157 = extractvalue { i64, i1 } %t7158, 0
  %t7159 = extractvalue { i64, i1 } %t7158, 1
  br i1 %t7159, label %szbad7160, label %szok7161
szbad7160:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7161:
  store i64 %t7157, ptr %v6895
  br label %head6896
done6898:
  store %List zeroinitializer, ptr %v7162
  store %List zeroinitializer, ptr %v7163
  %t7164 = load i64, ptr %v6887
  store i64 %t7164, ptr %v7165
  call void @__niv_push(ptr %v7163, ptr %v7165, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7166 = load i64, ptr %v6888
  store i64 %t7166, ptr %v7167
  call void @__niv_push(ptr %v7163, ptr %v7167, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7168 = load i64, ptr %v6889
  store i64 %t7168, ptr %v7169
  call void @__niv_push(ptr %v7163, ptr %v7169, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7170 = load i64, ptr %v6890
  store i64 %t7170, ptr %v7171
  call void @__niv_push(ptr %v7163, ptr %v7171, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7172 = load %List, ptr %v7163
  %t7173 = extractvalue %List %t7172, 0
  %t7174 = extractvalue %List %t7172, 2
  store i64 0, ptr %v7175
  br label %fhead7176
fhead7176:
  %t7180 = load i64, ptr %v7175
  %t7181 = icmp slt i64 %t7180, %t7173
  br i1 %t7181, label %fbody7177, label %fdone7179
fbody7177:
  %t7182 = getelementptr i64, ptr %t7174, i64 %t7180
  %t7183 = load i64, ptr %t7182
  store i64 %t7183, ptr %v7184
  store i64 0, ptr %v7185
  store i64 4, ptr %v7186
  br label %chead7187
chead7187:
  %t7191 = load i64, ptr %v7185
  %t7192 = load i64, ptr %v7186
  %t7193 = icmp slt i64 %t7191, %t7192
  br i1 %t7193, label %cbody7188, label %cdone7190
cbody7188:
  %t7194 = load i64, ptr %v7184
  %t7196 = load i64, ptr %v7185
  %t7198 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 8, i64 %t7196)
  %t7197 = extractvalue { i64, i1 } %t7198, 0
  %t7199 = extractvalue { i64, i1 } %t7198, 1
  br i1 %t7199, label %szbad7200, label %szok7201
szbad7200:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7201:
  %t7202 = icmp uge i64 %t7197, 64
  br i1 %t7202, label %szbad7203, label %szok7204
szbad7203:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok7204:
  %t7195 = ashr i64 %t7194, %t7197
  %t7205 = and i64 %t7195, 255
  %t7206 = call ptr @"nv.h_hex2"(i64 %t7205)
  store ptr %t7206, ptr %v7207
  call void @__niv_push(ptr %v7162, ptr %v7207, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep7189
cstep7189:
  %t7208 = load i64, ptr %v7185
  %t7209 = add i64 %t7208, 1
  store i64 %t7209, ptr %v7185
  br label %chead7187
cdone7190:
  br label %fstep7178
fstep7178:
  %t7210 = load i64, ptr %v7175
  %t7211 = add i64 %t7210, 1
  store i64 %t7211, ptr %v7175
  br label %fhead7176
fdone7179:
  %t7212 = load %List, ptr %v7162
  %t7213 = call ptr @"join.String"(%List %t7212, ptr @.s2)
  ret ptr %t7213
}
define ptr @"nv.b64_table"() {
entry:
  br label %start
start:
  ret ptr @.s236
}
define ptr @"nv.base64_encode"(ptr %a0) {
entry:
  %v7214 = alloca ptr
  %v7217 = alloca %List
  %v7219 = alloca ptr
  %v7221 = alloca %List
  %v7223 = alloca %List
  %v7224 = alloca %List
  %v7225 = alloca i64
  %v7241 = alloca i64
  %v7250 = alloca i64
  %v7251 = alloca i64
  %v7252 = alloca i64
  %v7312 = alloca i64
  %v7327 = alloca ptr
  %v7342 = alloca ptr
  %v7362 = alloca ptr
  %v7363 = alloca ptr
  %v7379 = alloca ptr
  %v7380 = alloca ptr
  store ptr %a0, ptr %v7214
  br label %start
start:
  %t7215 = load ptr, ptr %v7214
  %t7216 = call %List @"nv.h_bytes"(ptr %t7215)
  store %List %t7216, ptr %v7217
  %t7218 = call ptr @"nv.b64_table"()
  store ptr %t7218, ptr %v7219
  %t7220 = load ptr, ptr %v7219
  call void @nv_chars(ptr %v7221, ptr %t7220)
  %t7222 = load %List, ptr %v7221
  store %List %t7222, ptr %v7223
  store %List zeroinitializer, ptr %v7224
  store i64 0, ptr %v7225
  br label %head7226
head7226:
  %t7229 = load i64, ptr %v7225
  %t7230 = load %List, ptr %v7217
  %t7231 = extractvalue %List %t7230, 0
  %t7232 = icmp slt i64 %t7229, %t7231
  br i1 %t7232, label %body7227, label %done7228
body7227:
  %t7233 = load %List, ptr %v7217
  %t7234 = extractvalue %List %t7233, 0
  %t7235 = load i64, ptr %v7225
  %t7237 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7234, i64 %t7235)
  %t7236 = extractvalue { i64, i1 } %t7237, 0
  %t7238 = extractvalue { i64, i1 } %t7237, 1
  br i1 %t7238, label %szbad7239, label %szok7240
szbad7239:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7240:
  store i64 %t7236, ptr %v7241
  %t7242 = load i64, ptr %v7225
  %t7243 = getelementptr %List, ptr %v7217, i32 0, i32 0
  %t7244 = load i64, ptr %t7243
  %t7245 = call i64 @__niv_idx(i64 %t7244, i64 %t7242, ptr @.s237)
  %t7246 = getelementptr %List, ptr %v7217, i32 0, i32 2
  %t7247 = load ptr, ptr %t7246
  %t7248 = getelementptr i64, ptr %t7247, i64 %t7245
  %t7249 = load i64, ptr %t7248
  store i64 %t7249, ptr %v7250
  store i64 0, ptr %v7251
  store i64 0, ptr %v7252
  %t7254 = load i64, ptr %v7241
  %t7255 = icmp sgt i64 %t7254, 1
  br i1 %t7255, label %then7256, label %else7257
then7256:
  %t7258 = load i64, ptr %v7225
  %t7260 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7258, i64 1)
  %t7259 = extractvalue { i64, i1 } %t7260, 0
  %t7261 = extractvalue { i64, i1 } %t7260, 1
  br i1 %t7261, label %szbad7262, label %szok7263
szbad7262:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7263:
  %t7264 = getelementptr %List, ptr %v7217, i32 0, i32 0
  %t7265 = load i64, ptr %t7264
  %t7266 = call i64 @__niv_idx(i64 %t7265, i64 %t7259, ptr @.s237)
  %t7267 = getelementptr %List, ptr %v7217, i32 0, i32 2
  %t7268 = load ptr, ptr %t7267
  %t7269 = getelementptr i64, ptr %t7268, i64 %t7266
  %t7270 = load i64, ptr %t7269
  store i64 %t7270, ptr %v7251
  br label %endif7253
else7257:
  br label %endif7253
endif7253:
  %t7272 = load i64, ptr %v7241
  %t7273 = icmp sgt i64 %t7272, 2
  br i1 %t7273, label %then7274, label %else7275
then7274:
  %t7276 = load i64, ptr %v7225
  %t7278 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7276, i64 2)
  %t7277 = extractvalue { i64, i1 } %t7278, 0
  %t7279 = extractvalue { i64, i1 } %t7278, 1
  br i1 %t7279, label %szbad7280, label %szok7281
szbad7280:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7281:
  %t7282 = getelementptr %List, ptr %v7217, i32 0, i32 0
  %t7283 = load i64, ptr %t7282
  %t7284 = call i64 @__niv_idx(i64 %t7283, i64 %t7277, ptr @.s237)
  %t7285 = getelementptr %List, ptr %v7217, i32 0, i32 2
  %t7286 = load ptr, ptr %t7285
  %t7287 = getelementptr i64, ptr %t7286, i64 %t7284
  %t7288 = load i64, ptr %t7287
  store i64 %t7288, ptr %v7252
  br label %endif7271
else7275:
  br label %endif7271
endif7271:
  %t7289 = load i64, ptr %v7250
  %t7291 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t7289, i64 65536)
  %t7290 = extractvalue { i64, i1 } %t7291, 0
  %t7292 = extractvalue { i64, i1 } %t7291, 1
  br i1 %t7292, label %szbad7293, label %szok7294
szbad7293:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7294:
  %t7295 = load i64, ptr %v7251
  %t7297 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t7295, i64 256)
  %t7296 = extractvalue { i64, i1 } %t7297, 0
  %t7298 = extractvalue { i64, i1 } %t7297, 1
  br i1 %t7298, label %szbad7299, label %szok7300
szbad7299:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7300:
  %t7302 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7290, i64 %t7296)
  %t7301 = extractvalue { i64, i1 } %t7302, 0
  %t7303 = extractvalue { i64, i1 } %t7302, 1
  br i1 %t7303, label %szbad7304, label %szok7305
szbad7304:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7305:
  %t7306 = load i64, ptr %v7252
  %t7308 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7301, i64 %t7306)
  %t7307 = extractvalue { i64, i1 } %t7308, 0
  %t7309 = extractvalue { i64, i1 } %t7308, 1
  br i1 %t7309, label %szbad7310, label %szok7311
szbad7310:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7311:
  store i64 %t7307, ptr %v7312
  %t7313 = load i64, ptr %v7312
  %t7315 = icmp uge i64 18, 64
  br i1 %t7315, label %szbad7316, label %szok7317
szbad7316:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok7317:
  %t7314 = ashr i64 %t7313, 18
  %t7318 = and i64 %t7314, 63
  %t7319 = getelementptr %List, ptr %v7223, i32 0, i32 0
  %t7320 = load i64, ptr %t7319
  %t7321 = call i64 @__niv_idx(i64 %t7320, i64 %t7318, ptr @.s238)
  %t7322 = getelementptr %List, ptr %v7223, i32 0, i32 2
  %t7323 = load ptr, ptr %t7322
  %t7324 = getelementptr i32, ptr %t7323, i64 %t7321
  %t7325 = load i32, ptr %t7324
  %t7326 = call ptr @nv_chr_str(i32 %t7325)
  store ptr %t7326, ptr %v7327
  call void @__niv_push(ptr %v7224, ptr %v7327, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t7328 = load i64, ptr %v7312
  %t7330 = icmp uge i64 12, 64
  br i1 %t7330, label %szbad7331, label %szok7332
szbad7331:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok7332:
  %t7329 = ashr i64 %t7328, 12
  %t7333 = and i64 %t7329, 63
  %t7334 = getelementptr %List, ptr %v7223, i32 0, i32 0
  %t7335 = load i64, ptr %t7334
  %t7336 = call i64 @__niv_idx(i64 %t7335, i64 %t7333, ptr @.s238)
  %t7337 = getelementptr %List, ptr %v7223, i32 0, i32 2
  %t7338 = load ptr, ptr %t7337
  %t7339 = getelementptr i32, ptr %t7338, i64 %t7336
  %t7340 = load i32, ptr %t7339
  %t7341 = call ptr @nv_chr_str(i32 %t7340)
  store ptr %t7341, ptr %v7342
  call void @__niv_push(ptr %v7224, ptr %v7342, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t7344 = load i64, ptr %v7241
  %t7345 = icmp sgt i64 %t7344, 1
  br i1 %t7345, label %then7346, label %else7347
then7346:
  %t7348 = load i64, ptr %v7312
  %t7350 = icmp uge i64 6, 64
  br i1 %t7350, label %szbad7351, label %szok7352
szbad7351:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok7352:
  %t7349 = ashr i64 %t7348, 6
  %t7353 = and i64 %t7349, 63
  %t7354 = getelementptr %List, ptr %v7223, i32 0, i32 0
  %t7355 = load i64, ptr %t7354
  %t7356 = call i64 @__niv_idx(i64 %t7355, i64 %t7353, ptr @.s238)
  %t7357 = getelementptr %List, ptr %v7223, i32 0, i32 2
  %t7358 = load ptr, ptr %t7357
  %t7359 = getelementptr i32, ptr %t7358, i64 %t7356
  %t7360 = load i32, ptr %t7359
  %t7361 = call ptr @nv_chr_str(i32 %t7360)
  store ptr %t7361, ptr %v7362
  call void @__niv_push(ptr %v7224, ptr %v7362, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif7343
else7347:
  store ptr @.s239, ptr %v7363
  call void @__niv_push(ptr %v7224, ptr %v7363, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif7343
endif7343:
  %t7365 = load i64, ptr %v7241
  %t7366 = icmp sgt i64 %t7365, 2
  br i1 %t7366, label %then7367, label %else7368
then7367:
  %t7369 = load i64, ptr %v7312
  %t7370 = and i64 %t7369, 63
  %t7371 = getelementptr %List, ptr %v7223, i32 0, i32 0
  %t7372 = load i64, ptr %t7371
  %t7373 = call i64 @__niv_idx(i64 %t7372, i64 %t7370, ptr @.s238)
  %t7374 = getelementptr %List, ptr %v7223, i32 0, i32 2
  %t7375 = load ptr, ptr %t7374
  %t7376 = getelementptr i32, ptr %t7375, i64 %t7373
  %t7377 = load i32, ptr %t7376
  %t7378 = call ptr @nv_chr_str(i32 %t7377)
  store ptr %t7378, ptr %v7379
  call void @__niv_push(ptr %v7224, ptr %v7379, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif7364
else7368:
  store ptr @.s239, ptr %v7380
  call void @__niv_push(ptr %v7224, ptr %v7380, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif7364
endif7364:
  %t7381 = load i64, ptr %v7225
  %t7383 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7381, i64 3)
  %t7382 = extractvalue { i64, i1 } %t7383, 0
  %t7384 = extractvalue { i64, i1 } %t7383, 1
  br i1 %t7384, label %szbad7385, label %szok7386
szbad7385:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7386:
  store i64 %t7382, ptr %v7225
  br label %head7226
done7228:
  %t7387 = load %List, ptr %v7224
  %t7388 = call ptr @"join.String"(%List %t7387, ptr @.s2)
  ret ptr %t7388
}
define { i8, ptr } @"nv.h_utf8"(%List %a0) {
entry:
  %v7389 = alloca %List
  %v7390 = alloca %List
  %v7391 = alloca i64
  %v7394 = alloca i64
  %v7409 = alloca i64
  %v7418 = alloca ptr
  %v7425 = alloca i64
  %v7426 = alloca i64
  %v7427 = alloca i64
  %v7428 = alloca i64
  %v7432 = alloca i1
  %v7448 = alloca i1
  %v7474 = alloca i1
  %v7525 = alloca i64
  %v7526 = alloca i64
  %v7548 = alloca i64
  %v7549 = alloca i64
  %v7550 = alloca i64
  %v7562 = alloca i1
  %v7595 = alloca ptr
  store %List %a0, ptr %v7389
  br label %start
start:
  store %List zeroinitializer, ptr %v7390
  store i64 0, ptr %v7391
  %t7392 = load %List, ptr %v7389
  %t7393 = extractvalue %List %t7392, 0
  store i64 %t7393, ptr %v7394
  br label %head7395
head7395:
  %t7398 = load i64, ptr %v7391
  %t7399 = load i64, ptr %v7394
  %t7400 = icmp slt i64 %t7398, %t7399
  br i1 %t7400, label %body7396, label %done7397
body7396:
  %t7401 = load i64, ptr %v7391
  %t7402 = getelementptr %List, ptr %v7389, i32 0, i32 0
  %t7403 = load i64, ptr %t7402
  %t7404 = call i64 @__niv_idx(i64 %t7403, i64 %t7401, ptr @.s237)
  %t7405 = getelementptr %List, ptr %v7389, i32 0, i32 2
  %t7406 = load ptr, ptr %t7405
  %t7407 = getelementptr i64, ptr %t7406, i64 %t7404
  %t7408 = load i64, ptr %t7407
  store i64 %t7408, ptr %v7409
  %t7411 = load i64, ptr %v7409
  %t7412 = icmp slt i64 %t7411, 128
  br i1 %t7412, label %then7413, label %else7414
then7413:
  %t7415 = load i64, ptr %v7409
  %t7416 = trunc i64 %t7415 to i32
  %t7417 = call ptr @nv_chr_str(i32 %t7416)
  store ptr %t7417, ptr %v7418
  call void @__niv_push(ptr %v7390, ptr %v7418, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t7419 = load i64, ptr %v7391
  %t7421 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7419, i64 1)
  %t7420 = extractvalue { i64, i1 } %t7421, 0
  %t7422 = extractvalue { i64, i1 } %t7421, 1
  br i1 %t7422, label %szbad7423, label %szok7424
szbad7423:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7424:
  store i64 %t7420, ptr %v7391
  br label %head7395
else7414:
  br label %endif7410
endif7410:
  store i64 0, ptr %v7425
  store i64 0, ptr %v7426
  store i64 128, ptr %v7427
  store i64 191, ptr %v7428
  %t7430 = load i64, ptr %v7409
  %t7431 = icmp sge i64 %t7430, 194
  store i1 %t7431, ptr %v7432
  br i1 %t7431, label %rhs7433, label %done7434
rhs7433:
  %t7435 = load i64, ptr %v7409
  %t7436 = icmp sle i64 %t7435, 223
  store i1 %t7436, ptr %v7432
  br label %done7434
done7434:
  %t7437 = load i1, ptr %v7432
  br i1 %t7437, label %then7438, label %else7439
then7438:
  store i64 1, ptr %v7425
  %t7440 = load i64, ptr %v7409
  %t7442 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7440, i64 192)
  %t7441 = extractvalue { i64, i1 } %t7442, 0
  %t7443 = extractvalue { i64, i1 } %t7442, 1
  br i1 %t7443, label %szbad7444, label %szok7445
szbad7444:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7445:
  store i64 %t7441, ptr %v7426
  br label %endif7429
else7439:
  %t7446 = load i64, ptr %v7409
  %t7447 = icmp sge i64 %t7446, 224
  store i1 %t7447, ptr %v7448
  br i1 %t7447, label %rhs7449, label %done7450
rhs7449:
  %t7451 = load i64, ptr %v7409
  %t7452 = icmp sle i64 %t7451, 239
  store i1 %t7452, ptr %v7448
  br label %done7450
done7450:
  %t7453 = load i1, ptr %v7448
  br i1 %t7453, label %then7454, label %else7455
then7454:
  store i64 2, ptr %v7425
  %t7456 = load i64, ptr %v7409
  %t7458 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7456, i64 224)
  %t7457 = extractvalue { i64, i1 } %t7458, 0
  %t7459 = extractvalue { i64, i1 } %t7458, 1
  br i1 %t7459, label %szbad7460, label %szok7461
szbad7460:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7461:
  store i64 %t7457, ptr %v7426
  %t7463 = load i64, ptr %v7409
  %t7464 = icmp eq i64 %t7463, 224
  br i1 %t7464, label %then7465, label %else7466
then7465:
  store i64 160, ptr %v7427
  br label %endif7462
else7466:
  br label %endif7462
endif7462:
  %t7468 = load i64, ptr %v7409
  %t7469 = icmp eq i64 %t7468, 237
  br i1 %t7469, label %then7470, label %else7471
then7470:
  store i64 159, ptr %v7428
  br label %endif7467
else7471:
  br label %endif7467
endif7467:
  br label %endif7429
else7455:
  %t7472 = load i64, ptr %v7409
  %t7473 = icmp sge i64 %t7472, 240
  store i1 %t7473, ptr %v7474
  br i1 %t7473, label %rhs7475, label %done7476
rhs7475:
  %t7477 = load i64, ptr %v7409
  %t7478 = icmp sle i64 %t7477, 244
  store i1 %t7478, ptr %v7474
  br label %done7476
done7476:
  %t7479 = load i1, ptr %v7474
  br i1 %t7479, label %then7480, label %else7481
then7480:
  store i64 3, ptr %v7425
  %t7482 = load i64, ptr %v7409
  %t7484 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7482, i64 240)
  %t7483 = extractvalue { i64, i1 } %t7484, 0
  %t7485 = extractvalue { i64, i1 } %t7484, 1
  br i1 %t7485, label %szbad7486, label %szok7487
szbad7486:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7487:
  store i64 %t7483, ptr %v7426
  %t7489 = load i64, ptr %v7409
  %t7490 = icmp eq i64 %t7489, 240
  br i1 %t7490, label %then7491, label %else7492
then7491:
  store i64 144, ptr %v7427
  br label %endif7488
else7492:
  br label %endif7488
endif7488:
  %t7494 = load i64, ptr %v7409
  %t7495 = icmp eq i64 %t7494, 244
  br i1 %t7495, label %then7496, label %else7497
then7496:
  store i64 143, ptr %v7428
  br label %endif7493
else7497:
  br label %endif7493
endif7493:
  br label %endif7429
else7481:
  %t7498 = insertvalue { i8, ptr } undef, i8 0, 0
  %t7499 = insertvalue { i8, ptr } %t7498, ptr @.s2, 1
  ret { i8, ptr } %t7499
endif7429:
  %t7501 = load i64, ptr %v7391
  %t7502 = load i64, ptr %v7425
  %t7504 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7501, i64 %t7502)
  %t7503 = extractvalue { i64, i1 } %t7504, 0
  %t7505 = extractvalue { i64, i1 } %t7504, 1
  br i1 %t7505, label %szbad7506, label %szok7507
szbad7506:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7507:
  %t7508 = load i64, ptr %v7394
  %t7510 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7508, i64 1)
  %t7509 = extractvalue { i64, i1 } %t7510, 0
  %t7511 = extractvalue { i64, i1 } %t7510, 1
  br i1 %t7511, label %szbad7512, label %szok7513
szbad7512:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7513:
  %t7514 = icmp sgt i64 %t7503, %t7509
  br i1 %t7514, label %then7515, label %else7516
then7515:
  %t7517 = insertvalue { i8, ptr } undef, i8 0, 0
  %t7518 = insertvalue { i8, ptr } %t7517, ptr @.s2, 1
  ret { i8, ptr } %t7518
else7516:
  br label %endif7500
endif7500:
  %t7519 = load i64, ptr %v7425
  %t7521 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7519, i64 1)
  %t7520 = extractvalue { i64, i1 } %t7521, 0
  %t7522 = extractvalue { i64, i1 } %t7521, 1
  br i1 %t7522, label %szbad7523, label %szok7524
szbad7523:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7524:
  store i64 1, ptr %v7525
  store i64 %t7520, ptr %v7526
  br label %chead7527
chead7527:
  %t7531 = load i64, ptr %v7525
  %t7532 = load i64, ptr %v7526
  %t7533 = icmp slt i64 %t7531, %t7532
  br i1 %t7533, label %cbody7528, label %cdone7530
cbody7528:
  %t7534 = load i64, ptr %v7391
  %t7535 = load i64, ptr %v7525
  %t7537 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7534, i64 %t7535)
  %t7536 = extractvalue { i64, i1 } %t7537, 0
  %t7538 = extractvalue { i64, i1 } %t7537, 1
  br i1 %t7538, label %szbad7539, label %szok7540
szbad7539:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7540:
  %t7541 = getelementptr %List, ptr %v7389, i32 0, i32 0
  %t7542 = load i64, ptr %t7541
  %t7543 = call i64 @__niv_idx(i64 %t7542, i64 %t7536, ptr @.s237)
  %t7544 = getelementptr %List, ptr %v7389, i32 0, i32 2
  %t7545 = load ptr, ptr %t7544
  %t7546 = getelementptr i64, ptr %t7545, i64 %t7543
  %t7547 = load i64, ptr %t7546
  store i64 %t7547, ptr %v7548
  store i64 128, ptr %v7549
  store i64 191, ptr %v7550
  %t7552 = load i64, ptr %v7525
  %t7553 = icmp eq i64 %t7552, 1
  br i1 %t7553, label %then7554, label %else7555
then7554:
  %t7556 = load i64, ptr %v7427
  store i64 %t7556, ptr %v7549
  %t7557 = load i64, ptr %v7428
  store i64 %t7557, ptr %v7550
  br label %endif7551
else7555:
  br label %endif7551
endif7551:
  %t7559 = load i64, ptr %v7548
  %t7560 = load i64, ptr %v7549
  %t7561 = icmp slt i64 %t7559, %t7560
  store i1 %t7561, ptr %v7562
  br i1 %t7561, label %done7564, label %rhs7563
rhs7563:
  %t7565 = load i64, ptr %v7548
  %t7566 = load i64, ptr %v7550
  %t7567 = icmp sgt i64 %t7565, %t7566
  store i1 %t7567, ptr %v7562
  br label %done7564
done7564:
  %t7568 = load i1, ptr %v7562
  br i1 %t7568, label %then7569, label %else7570
then7569:
  %t7571 = insertvalue { i8, ptr } undef, i8 0, 0
  %t7572 = insertvalue { i8, ptr } %t7571, ptr @.s2, 1
  ret { i8, ptr } %t7572
else7570:
  br label %endif7558
endif7558:
  %t7573 = load i64, ptr %v7426
  %t7575 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t7573, i64 64)
  %t7574 = extractvalue { i64, i1 } %t7575, 0
  %t7576 = extractvalue { i64, i1 } %t7575, 1
  br i1 %t7576, label %szbad7577, label %szok7578
szbad7577:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7578:
  %t7579 = load i64, ptr %v7548
  %t7581 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7579, i64 128)
  %t7580 = extractvalue { i64, i1 } %t7581, 0
  %t7582 = extractvalue { i64, i1 } %t7581, 1
  br i1 %t7582, label %szbad7583, label %szok7584
szbad7583:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7584:
  %t7586 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7574, i64 %t7580)
  %t7585 = extractvalue { i64, i1 } %t7586, 0
  %t7587 = extractvalue { i64, i1 } %t7586, 1
  br i1 %t7587, label %szbad7588, label %szok7589
szbad7588:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7589:
  store i64 %t7585, ptr %v7426
  br label %cstep7529
cstep7529:
  %t7590 = load i64, ptr %v7525
  %t7591 = add i64 %t7590, 1
  store i64 %t7591, ptr %v7525
  br label %chead7527
cdone7530:
  %t7592 = load i64, ptr %v7426
  %t7593 = trunc i64 %t7592 to i32
  %t7594 = call ptr @nv_chr_str(i32 %t7593)
  store ptr %t7594, ptr %v7595
  call void @__niv_push(ptr %v7390, ptr %v7595, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t7596 = load i64, ptr %v7391
  %t7597 = load i64, ptr %v7425
  %t7599 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7596, i64 %t7597)
  %t7598 = extractvalue { i64, i1 } %t7599, 0
  %t7600 = extractvalue { i64, i1 } %t7599, 1
  br i1 %t7600, label %szbad7601, label %szok7602
szbad7601:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7602:
  %t7604 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7598, i64 1)
  %t7603 = extractvalue { i64, i1 } %t7604, 0
  %t7605 = extractvalue { i64, i1 } %t7604, 1
  br i1 %t7605, label %szbad7606, label %szok7607
szbad7606:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7607:
  store i64 %t7603, ptr %v7391
  br label %head7395
done7397:
  %t7608 = load %List, ptr %v7390
  %t7609 = call ptr @"join.String"(%List %t7608, ptr @.s2)
  %t7610 = insertvalue { i8, ptr } undef, i8 1, 0
  %t7611 = insertvalue { i8, ptr } %t7610, ptr %t7609, 1
  ret { i8, ptr } %t7611
}
define { i8, ptr, ptr } @"nv.base64_decode"(ptr %a0) {
entry:
  %v7612 = alloca ptr
  %v7613 = alloca i64
  %v7614 = alloca i64
  %v7615 = alloca %List
  %v7617 = alloca %List
  %v7621 = alloca i64
  %v7630 = alloca i32
  %v7633 = alloca i64
  %v7637 = alloca i1
  %v7643 = alloca i1
  %v7648 = alloca i1
  %v7655 = alloca i1
  %v7664 = alloca i64
  %v7668 = alloca i1
  %v7685 = alloca i1
  %v7702 = alloca i1
  %v7719 = alloca i1
  %v7730 = alloca i1
  %v7786 = alloca i64
  %v7803 = alloca { i8, ptr }
  store ptr %a0, ptr %v7612
  br label %start
start:
  store i64 0, ptr %v7613
  store i64 0, ptr %v7614
  store %List zeroinitializer, ptr %v7615
  %t7616 = load ptr, ptr %v7612
  call void @nv_chars(ptr %v7617, ptr %t7616)
  %t7618 = load %List, ptr %v7617
  %t7619 = extractvalue %List %t7618, 0
  %t7620 = extractvalue %List %t7618, 2
  store i64 0, ptr %v7621
  br label %fhead7622
fhead7622:
  %t7626 = load i64, ptr %v7621
  %t7627 = icmp slt i64 %t7626, %t7619
  br i1 %t7627, label %fbody7623, label %fdone7625
fbody7623:
  %t7628 = getelementptr i32, ptr %t7620, i64 %t7626
  %t7629 = load i32, ptr %t7628
  store i32 %t7629, ptr %v7630
  %t7631 = load i32, ptr %v7630
  %t7632 = zext i32 %t7631 to i64
  store i64 %t7632, ptr %v7633
  %t7635 = load i32, ptr %v7630
  %t7636 = icmp eq i32 %t7635, 32
  store i1 %t7636, ptr %v7637
  br i1 %t7636, label %done7639, label %rhs7638
rhs7638:
  %t7640 = load i64, ptr %v7633
  %t7641 = icmp eq i64 %t7640, 61
  store i1 %t7641, ptr %v7637
  br label %done7639
done7639:
  %t7642 = load i1, ptr %v7637
  store i1 %t7642, ptr %v7643
  br i1 %t7642, label %done7645, label %rhs7644
rhs7644:
  %t7646 = load i64, ptr %v7633
  %t7647 = icmp sge i64 %t7646, 9
  store i1 %t7647, ptr %v7648
  br i1 %t7647, label %rhs7649, label %done7650
rhs7649:
  %t7651 = load i64, ptr %v7633
  %t7652 = icmp sle i64 %t7651, 13
  store i1 %t7652, ptr %v7648
  br label %done7650
done7650:
  %t7653 = load i1, ptr %v7648
  store i1 %t7653, ptr %v7643
  br label %done7645
done7645:
  %t7654 = load i1, ptr %v7643
  store i1 %t7654, ptr %v7655
  br i1 %t7654, label %done7657, label %rhs7656
rhs7656:
  %t7658 = load i64, ptr %v7633
  %t7659 = call i1 @"nv.jp_space"(i64 %t7658)
  store i1 %t7659, ptr %v7655
  br label %done7657
done7657:
  %t7660 = load i1, ptr %v7655
  br i1 %t7660, label %then7661, label %else7662
then7661:
  br label %fstep7624
else7662:
  br label %endif7634
endif7634:
  %t7663 = sub i64 0, 1
  store i64 %t7663, ptr %v7664
  %t7666 = load i64, ptr %v7633
  %t7667 = icmp sge i64 %t7666, 65
  store i1 %t7667, ptr %v7668
  br i1 %t7667, label %rhs7669, label %done7670
rhs7669:
  %t7671 = load i64, ptr %v7633
  %t7672 = icmp sle i64 %t7671, 90
  store i1 %t7672, ptr %v7668
  br label %done7670
done7670:
  %t7673 = load i1, ptr %v7668
  br i1 %t7673, label %then7674, label %else7675
then7674:
  %t7676 = load i64, ptr %v7633
  %t7678 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7676, i64 65)
  %t7677 = extractvalue { i64, i1 } %t7678, 0
  %t7679 = extractvalue { i64, i1 } %t7678, 1
  br i1 %t7679, label %szbad7680, label %szok7681
szbad7680:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7681:
  store i64 %t7677, ptr %v7664
  br label %endif7665
else7675:
  br label %endif7665
endif7665:
  %t7683 = load i64, ptr %v7633
  %t7684 = icmp sge i64 %t7683, 97
  store i1 %t7684, ptr %v7685
  br i1 %t7684, label %rhs7686, label %done7687
rhs7686:
  %t7688 = load i64, ptr %v7633
  %t7689 = icmp sle i64 %t7688, 122
  store i1 %t7689, ptr %v7685
  br label %done7687
done7687:
  %t7690 = load i1, ptr %v7685
  br i1 %t7690, label %then7691, label %else7692
then7691:
  %t7693 = load i64, ptr %v7633
  %t7695 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7693, i64 71)
  %t7694 = extractvalue { i64, i1 } %t7695, 0
  %t7696 = extractvalue { i64, i1 } %t7695, 1
  br i1 %t7696, label %szbad7697, label %szok7698
szbad7697:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7698:
  store i64 %t7694, ptr %v7664
  br label %endif7682
else7692:
  br label %endif7682
endif7682:
  %t7700 = load i64, ptr %v7633
  %t7701 = icmp sge i64 %t7700, 48
  store i1 %t7701, ptr %v7702
  br i1 %t7701, label %rhs7703, label %done7704
rhs7703:
  %t7705 = load i64, ptr %v7633
  %t7706 = icmp sle i64 %t7705, 57
  store i1 %t7706, ptr %v7702
  br label %done7704
done7704:
  %t7707 = load i1, ptr %v7702
  br i1 %t7707, label %then7708, label %else7709
then7708:
  %t7710 = load i64, ptr %v7633
  %t7712 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7710, i64 4)
  %t7711 = extractvalue { i64, i1 } %t7712, 0
  %t7713 = extractvalue { i64, i1 } %t7712, 1
  br i1 %t7713, label %szbad7714, label %szok7715
szbad7714:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7715:
  store i64 %t7711, ptr %v7664
  br label %endif7699
else7709:
  br label %endif7699
endif7699:
  %t7717 = load i64, ptr %v7633
  %t7718 = icmp eq i64 %t7717, 43
  store i1 %t7718, ptr %v7719
  br i1 %t7718, label %done7721, label %rhs7720
rhs7720:
  %t7722 = load i64, ptr %v7633
  %t7723 = icmp eq i64 %t7722, 45
  store i1 %t7723, ptr %v7719
  br label %done7721
done7721:
  %t7724 = load i1, ptr %v7719
  br i1 %t7724, label %then7725, label %else7726
then7725:
  store i64 62, ptr %v7664
  br label %endif7716
else7726:
  br label %endif7716
endif7716:
  %t7728 = load i64, ptr %v7633
  %t7729 = icmp eq i64 %t7728, 47
  store i1 %t7729, ptr %v7730
  br i1 %t7729, label %done7732, label %rhs7731
rhs7731:
  %t7733 = load i64, ptr %v7633
  %t7734 = icmp eq i64 %t7733, 95
  store i1 %t7734, ptr %v7730
  br label %done7732
done7732:
  %t7735 = load i1, ptr %v7730
  br i1 %t7735, label %then7736, label %else7737
then7736:
  store i64 63, ptr %v7664
  br label %endif7727
else7737:
  br label %endif7727
endif7727:
  %t7739 = load i64, ptr %v7664
  %t7740 = icmp slt i64 %t7739, 0
  br i1 %t7740, label %then7741, label %else7742
then7741:
  %t7743 = load i32, ptr %v7630
  %t7744 = call ptr @nv_chr_str(i32 %t7743)
  %t7745 = call ptr @__niv_cat(ptr @.s63, ptr %t7744)
  %t7746 = call ptr @__niv_cat(ptr %t7745, ptr @.s240)
  %t7747 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t7748 = insertvalue { i8, ptr, ptr } %t7747, ptr @.s2, 1
  %t7749 = insertvalue { i8, ptr, ptr } %t7748, ptr %t7746, 2
  ret { i8, ptr, ptr } %t7749
else7742:
  br label %endif7738
endif7738:
  %t7750 = load i64, ptr %v7613
  %t7752 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t7750, i64 64)
  %t7751 = extractvalue { i64, i1 } %t7752, 0
  %t7753 = extractvalue { i64, i1 } %t7752, 1
  br i1 %t7753, label %szbad7754, label %szok7755
szbad7754:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok7755:
  %t7756 = load i64, ptr %v7664
  %t7758 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7751, i64 %t7756)
  %t7757 = extractvalue { i64, i1 } %t7758, 0
  %t7759 = extractvalue { i64, i1 } %t7758, 1
  br i1 %t7759, label %szbad7760, label %szok7761
szbad7760:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7761:
  store i64 %t7757, ptr %v7613
  %t7762 = load i64, ptr %v7614
  %t7764 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7762, i64 6)
  %t7763 = extractvalue { i64, i1 } %t7764, 0
  %t7765 = extractvalue { i64, i1 } %t7764, 1
  br i1 %t7765, label %szbad7766, label %szok7767
szbad7766:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7767:
  store i64 %t7763, ptr %v7614
  %t7769 = load i64, ptr %v7614
  %t7770 = icmp sge i64 %t7769, 8
  br i1 %t7770, label %then7771, label %else7772
then7771:
  %t7773 = load i64, ptr %v7614
  %t7775 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7773, i64 8)
  %t7774 = extractvalue { i64, i1 } %t7775, 0
  %t7776 = extractvalue { i64, i1 } %t7775, 1
  br i1 %t7776, label %szbad7777, label %szok7778
szbad7777:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7778:
  store i64 %t7774, ptr %v7614
  %t7779 = load i64, ptr %v7613
  %t7781 = load i64, ptr %v7614
  %t7782 = icmp uge i64 %t7781, 64
  br i1 %t7782, label %szbad7783, label %szok7784
szbad7783:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok7784:
  %t7780 = ashr i64 %t7779, %t7781
  %t7785 = and i64 %t7780, 255
  store i64 %t7785, ptr %v7786
  call void @__niv_push(ptr %v7615, ptr %v7786, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7787 = load i64, ptr %v7613
  %t7790 = load i64, ptr %v7614
  %t7791 = icmp uge i64 %t7790, 64
  br i1 %t7791, label %szbad7792, label %szok7793
szbad7792:
  call void @__niv_crash(ptr @.s227)
  unreachable
szok7793:
  %t7789 = shl i64 1, %t7790
  %t7795 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t7789, i64 1)
  %t7794 = extractvalue { i64, i1 } %t7795, 0
  %t7796 = extractvalue { i64, i1 } %t7795, 1
  br i1 %t7796, label %szbad7797, label %szok7798
szbad7797:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok7798:
  %t7788 = and i64 %t7787, %t7794
  store i64 %t7788, ptr %v7613
  br label %endif7768
else7772:
  br label %endif7768
endif7768:
  br label %fstep7624
fstep7624:
  %t7799 = load i64, ptr %v7621
  %t7800 = add i64 %t7799, 1
  store i64 %t7800, ptr %v7621
  br label %fhead7622
fdone7625:
  %t7801 = load %List, ptr %v7615
  %t7802 = call { i8, ptr } @"nv.h_utf8"(%List %t7801)
  store { i8, ptr } %t7802, ptr %v7803
  %t7805 = load { i8, ptr }, ptr %v7803
  %t7806 = extractvalue { i8, ptr } %t7805, 0
  %t7807 = icmp ne i8 %t7806, 0
  %t7808 = xor i1 %t7807, true
  br i1 %t7808, label %then7809, label %else7810
then7809:
  %t7811 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t7812 = insertvalue { i8, ptr, ptr } %t7811, ptr @.s2, 1
  %t7813 = insertvalue { i8, ptr, ptr } %t7812, ptr @.s241, 2
  ret { i8, ptr, ptr } %t7813
else7810:
  br label %endif7804
endif7804:
  %t7814 = load { i8, ptr }, ptr %v7803
  %t7815 = extractvalue { i8, ptr } %t7814, 0
  %t7816 = icmp ne i8 %t7815, 0
  br i1 %t7816, label %unwok7817, label %unwbad7818
unwbad7818:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok7817:
  %t7819 = extractvalue { i8, ptr } %t7814, 1
  %t7820 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t7821 = insertvalue { i8, ptr, ptr } %t7820, ptr %t7819, 1
  %t7822 = insertvalue { i8, ptr, ptr } %t7821, ptr null, 2
  ret { i8, ptr, ptr } %t7822
}
define ptr @"nv.json_key_text"(%"S.Json" %a0) {
entry:
  %v7823 = alloca %"S.Json"
  %v7831 = alloca ptr
  store %"S.Json" %a0, ptr %v7823
  br label %start
start:
  %t7824 = load %"S.Json", ptr %v7823
  %t7828 = extractvalue %"S.Json" %t7824, 0
  %t7829 = icmp eq i32 %t7828, 4
  %t7830 = extractvalue %"S.Json" %t7824, 4
  br i1 %t7829, label %mbody7826, label %mnext7827
mbody7826:
  store ptr %t7830, ptr %v7831
  %t7832 = load ptr, ptr %v7831
  ret ptr %t7832
mnext7827:
  br label %mend7825
mend7825:
  %t7833 = load %"S.Json", ptr %v7823
  %t7834 = call ptr @"nv.json_text"(%"S.Json" %t7833, i1 false)
  ret ptr %t7834
}
define void @"nv.rp_fail"(ptr %a0, ptr %a1) {
entry:
  %v7835 = alloca ptr
  store ptr %a1, ptr %v7835
  br label %start
start:
  %t7837 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t7838 = load ptr, ptr %t7837
  %t7840 = call i32 @strcmp(ptr %t7838, ptr @.s2)
  %t7839 = icmp eq i32 %t7840, 0
  br i1 %t7839, label %then7841, label %else7842
then7841:
  %t7843 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t7844 = load ptr, ptr %v7835
  store ptr %t7844, ptr %t7843
  br label %endif7836
else7842:
  br label %endif7836
endif7836:
  ret void
}
define i64 @"nv.rp_code"(ptr %a0, i64 %a1) {
entry:
  %v7845 = alloca i64
  %v7849 = alloca i1
  store i64 %a1, ptr %v7845
  br label %start
start:
  %t7847 = load i64, ptr %v7845
  %t7848 = icmp slt i64 %t7847, 0
  store i1 %t7848, ptr %v7849
  br i1 %t7848, label %done7851, label %rhs7850
rhs7850:
  %t7852 = load i64, ptr %v7845
  %t7853 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t7854 = load %List, ptr %t7853
  %t7855 = extractvalue %List %t7854, 0
  %t7856 = icmp sge i64 %t7852, %t7855
  store i1 %t7856, ptr %v7849
  br label %done7851
done7851:
  %t7857 = load i1, ptr %v7849
  br i1 %t7857, label %then7858, label %else7859
then7858:
  %t7860 = sub i64 0, 1
  ret i64 %t7860
else7859:
  br label %endif7846
endif7846:
  %t7861 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t7862 = load i64, ptr %v7845
  %t7863 = getelementptr %List, ptr %t7861, i32 0, i32 0
  %t7864 = load i64, ptr %t7863
  %t7865 = call i64 @__niv_idx(i64 %t7864, i64 %t7862, ptr @.s242)
  %t7866 = getelementptr %List, ptr %t7861, i32 0, i32 2
  %t7867 = load ptr, ptr %t7866
  %t7868 = getelementptr i64, ptr %t7867, i64 %t7865
  %t7869 = load i64, ptr %t7868
  ret i64 %t7869
}
define ptr @"nv.rp_chr"(i64 %a0) {
entry:
  %v7870 = alloca i64
  store i64 %a0, ptr %v7870
  br label %start
start:
  %t7871 = load i64, ptr %v7870
  %t7872 = trunc i64 %t7871 to i32
  %t7873 = call ptr @nv_chr_str(i32 %t7872)
  ret ptr %t7873
}
define i64 @"nv.rp_esc"(i64 %a0) {
entry:
  %v7874 = alloca i64
  store i64 %a0, ptr %v7874
  br label %start
start:
  %t7876 = load i64, ptr %v7874
  %t7877 = icmp eq i64 %t7876, 110
  br i1 %t7877, label %then7878, label %else7879
then7878:
  ret i64 10
else7879:
  br label %endif7875
endif7875:
  %t7881 = load i64, ptr %v7874
  %t7882 = icmp eq i64 %t7881, 116
  br i1 %t7882, label %then7883, label %else7884
then7883:
  ret i64 9
else7884:
  br label %endif7880
endif7880:
  %t7886 = load i64, ptr %v7874
  %t7887 = icmp eq i64 %t7886, 114
  br i1 %t7887, label %then7888, label %else7889
then7888:
  ret i64 13
else7889:
  br label %endif7885
endif7885:
  %t7890 = load i64, ptr %v7874
  ret i64 %t7890
}
define %List @"nv.rp_short"(i64 %a0) {
entry:
  %v7891 = alloca i64
  %v7892 = alloca %List
  %v7896 = alloca i1
  %v7904 = alloca %List
  %v7905 = alloca i64
  %v7906 = alloca i64
  %v7911 = alloca i1
  %v7919 = alloca %List
  %v7920 = alloca i64
  %v7921 = alloca i64
  %v7922 = alloca i64
  %v7923 = alloca i64
  %v7924 = alloca i64
  %v7925 = alloca i64
  %v7926 = alloca i64
  %v7927 = alloca i64
  %v7932 = alloca i1
  %v7940 = alloca %List
  %v7941 = alloca i64
  %v7942 = alloca i64
  %v7943 = alloca i64
  %v7944 = alloca i64
  %v7945 = alloca i64
  %v7946 = alloca i64
  %v7947 = alloca i64
  %v7948 = alloca i64
  store i64 %a0, ptr %v7891
  br label %start
start:
  store %List zeroinitializer, ptr %v7892
  %t7894 = load i64, ptr %v7891
  %t7895 = icmp eq i64 %t7894, 100
  store i1 %t7895, ptr %v7896
  br i1 %t7895, label %done7898, label %rhs7897
rhs7897:
  %t7899 = load i64, ptr %v7891
  %t7900 = icmp eq i64 %t7899, 68
  store i1 %t7900, ptr %v7896
  br label %done7898
done7898:
  %t7901 = load i1, ptr %v7896
  br i1 %t7901, label %then7902, label %else7903
then7902:
  store %List zeroinitializer, ptr %v7904
  store i64 48, ptr %v7905
  call void @__niv_push(ptr %v7904, ptr %v7905, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 57, ptr %v7906
  call void @__niv_push(ptr %v7904, ptr %v7906, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7907 = load %List, ptr %v7904
  store %List %t7907, ptr %v7892
  br label %endif7893
else7903:
  br label %endif7893
endif7893:
  %t7909 = load i64, ptr %v7891
  %t7910 = icmp eq i64 %t7909, 119
  store i1 %t7910, ptr %v7911
  br i1 %t7910, label %done7913, label %rhs7912
rhs7912:
  %t7914 = load i64, ptr %v7891
  %t7915 = icmp eq i64 %t7914, 87
  store i1 %t7915, ptr %v7911
  br label %done7913
done7913:
  %t7916 = load i1, ptr %v7911
  br i1 %t7916, label %then7917, label %else7918
then7917:
  store %List zeroinitializer, ptr %v7919
  store i64 97, ptr %v7920
  call void @__niv_push(ptr %v7919, ptr %v7920, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 122, ptr %v7921
  call void @__niv_push(ptr %v7919, ptr %v7921, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 65, ptr %v7922
  call void @__niv_push(ptr %v7919, ptr %v7922, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 90, ptr %v7923
  call void @__niv_push(ptr %v7919, ptr %v7923, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 48, ptr %v7924
  call void @__niv_push(ptr %v7919, ptr %v7924, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 57, ptr %v7925
  call void @__niv_push(ptr %v7919, ptr %v7925, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 95, ptr %v7926
  call void @__niv_push(ptr %v7919, ptr %v7926, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 95, ptr %v7927
  call void @__niv_push(ptr %v7919, ptr %v7927, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7928 = load %List, ptr %v7919
  store %List %t7928, ptr %v7892
  br label %endif7908
else7918:
  br label %endif7908
endif7908:
  %t7930 = load i64, ptr %v7891
  %t7931 = icmp eq i64 %t7930, 115
  store i1 %t7931, ptr %v7932
  br i1 %t7931, label %done7934, label %rhs7933
rhs7933:
  %t7935 = load i64, ptr %v7891
  %t7936 = icmp eq i64 %t7935, 83
  store i1 %t7936, ptr %v7932
  br label %done7934
done7934:
  %t7937 = load i1, ptr %v7932
  br i1 %t7937, label %then7938, label %else7939
then7938:
  store %List zeroinitializer, ptr %v7940
  store i64 32, ptr %v7941
  call void @__niv_push(ptr %v7940, ptr %v7941, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 32, ptr %v7942
  call void @__niv_push(ptr %v7940, ptr %v7942, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v7943
  call void @__niv_push(ptr %v7940, ptr %v7943, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 9, ptr %v7944
  call void @__niv_push(ptr %v7940, ptr %v7944, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v7945
  call void @__niv_push(ptr %v7940, ptr %v7945, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 10, ptr %v7946
  call void @__niv_push(ptr %v7940, ptr %v7946, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 13, ptr %v7947
  call void @__niv_push(ptr %v7940, ptr %v7947, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 13, ptr %v7948
  call void @__niv_push(ptr %v7940, ptr %v7948, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t7949 = load %List, ptr %v7940
  store %List %t7949, ptr %v7892
  br label %endif7929
else7939:
  br label %endif7929
endif7929:
  %t7950 = load %List, ptr %v7892
  %t7951 = call %List @"clone.List_of_Int"(%List %t7950)
  ret %List %t7951
}
define %"S.RN" @"nv.rp_alt"(ptr %a0) {
entry:
  %v7952 = alloca %List
  %v7954 = alloca %"S.RN"
  %v7956 = alloca %"S.RN"
  %v7964 = alloca i1
  %v7981 = alloca %"S.RN"
  %v7983 = alloca %"S.RN"
  br label %start
start:
  store %List zeroinitializer, ptr %v7952
  %t7953 = call %"S.RN" @"nv.rp_cat"(ptr %a0)
  store %"S.RN" %t7953, ptr %v7954
  %t7955 = load %"S.RN", ptr %v7954
  store %"S.RN" %t7955, ptr %v7956
  call void @__niv_push(ptr %v7952, ptr %v7956, i64 ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64))
  br label %head7957
head7957:
  %t7960 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t7961 = load ptr, ptr %t7960
  %t7963 = call i32 @strcmp(ptr %t7961, ptr @.s2)
  %t7962 = icmp eq i32 %t7963, 0
  store i1 %t7962, ptr %v7964
  br i1 %t7962, label %rhs7965, label %done7966
rhs7965:
  %t7967 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t7968 = load i64, ptr %t7967
  %t7969 = call i64 @"nv.rp_code"(ptr %a0, i64 %t7968)
  %t7970 = icmp eq i64 %t7969, 124
  store i1 %t7970, ptr %v7964
  br label %done7966
done7966:
  %t7971 = load i1, ptr %v7964
  br i1 %t7971, label %body7958, label %done7959
body7958:
  %t7972 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t7973 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t7974 = load i64, ptr %t7973
  %t7976 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7974, i64 1)
  %t7975 = extractvalue { i64, i1 } %t7976, 0
  %t7977 = extractvalue { i64, i1 } %t7976, 1
  br i1 %t7977, label %szbad7978, label %szok7979
szbad7978:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok7979:
  store i64 %t7975, ptr %t7972
  %t7980 = call %"S.RN" @"nv.rp_cat"(ptr %a0)
  store %"S.RN" %t7980, ptr %v7981
  %t7982 = load %"S.RN", ptr %v7981
  store %"S.RN" %t7982, ptr %v7983
  call void @__niv_push(ptr %v7952, ptr %v7983, i64 ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64))
  br label %head7957
done7959:
  %t7985 = load %List, ptr %v7952
  %t7986 = extractvalue %List %t7985, 0
  %t7987 = icmp eq i64 %t7986, 1
  br i1 %t7987, label %then7988, label %else7989
then7988:
  %t7990 = getelementptr %List, ptr %v7952, i32 0, i32 0
  %t7991 = load i64, ptr %t7990
  %t7992 = call i64 @__niv_idx(i64 %t7991, i64 0, ptr @.s243)
  %t7993 = getelementptr %List, ptr %v7952, i32 0, i32 2
  %t7994 = load ptr, ptr %t7993
  %t7995 = getelementptr %"S.RN", ptr %t7994, i64 %t7992
  %t7996 = load %"S.RN", ptr %t7995
  ret %"S.RN" %t7996
else7989:
  br label %endif7984
endif7984:
  %t7997 = insertvalue %"S.RN" undef, i32 7, 0
  %t7998 = load %List, ptr %v7952
  %t7999 = call %List @"clone.List_of_RN"(%List %t7998)
  %t8000 = insertvalue %"S.RN" %t7997, %List %t7999, 5
  ret %"S.RN" %t8000
}
define %"S.RN" @"nv.rp_cat"(ptr %a0) {
entry:
  %v8001 = alloca %List
  %v8009 = alloca i1
  %v8019 = alloca i1
  %v8027 = alloca i1
  %v8036 = alloca %"S.RN"
  %v8038 = alloca %"S.RN"
  br label %start
start:
  store %List zeroinitializer, ptr %v8001
  br label %head8002
head8002:
  %t8005 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t8006 = load ptr, ptr %t8005
  %t8008 = call i32 @strcmp(ptr %t8006, ptr @.s2)
  %t8007 = icmp eq i32 %t8008, 0
  store i1 %t8007, ptr %v8009
  br i1 %t8007, label %rhs8010, label %done8011
rhs8010:
  %t8012 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8013 = load i64, ptr %t8012
  %t8014 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8015 = load %List, ptr %t8014
  %t8016 = extractvalue %List %t8015, 0
  %t8017 = icmp slt i64 %t8013, %t8016
  store i1 %t8017, ptr %v8009
  br label %done8011
done8011:
  %t8018 = load i1, ptr %v8009
  store i1 %t8018, ptr %v8019
  br i1 %t8018, label %rhs8020, label %done8021
rhs8020:
  %t8022 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8023 = load i64, ptr %t8022
  %t8024 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8023)
  %t8025 = icmp ne i64 %t8024, 124
  store i1 %t8025, ptr %v8019
  br label %done8021
done8021:
  %t8026 = load i1, ptr %v8019
  store i1 %t8026, ptr %v8027
  br i1 %t8026, label %rhs8028, label %done8029
rhs8028:
  %t8030 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8031 = load i64, ptr %t8030
  %t8032 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8031)
  %t8033 = icmp ne i64 %t8032, 41
  store i1 %t8033, ptr %v8027
  br label %done8029
done8029:
  %t8034 = load i1, ptr %v8027
  br i1 %t8034, label %body8003, label %done8004
body8003:
  %t8035 = call %"S.RN" @"nv.rp_rep"(ptr %a0)
  store %"S.RN" %t8035, ptr %v8036
  %t8037 = load %"S.RN", ptr %v8036
  store %"S.RN" %t8037, ptr %v8038
  call void @__niv_push(ptr %v8001, ptr %v8038, i64 ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64))
  br label %head8002
done8004:
  %t8039 = insertvalue %"S.RN" undef, i32 6, 0
  %t8040 = load %List, ptr %v8001
  %t8041 = call %List @"clone.List_of_RN"(%List %t8040)
  %t8042 = insertvalue %"S.RN" %t8039, %List %t8041, 4
  ret %"S.RN" %t8042
}
define i64 @"nv.rp_num"(ptr %a0) {
entry:
  %v8045 = alloca i64
  %v8046 = alloca i64
  %v8056 = alloca i1
  %v8064 = alloca i1
  br label %start
start:
  %t8043 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8044 = load i64, ptr %t8043
  store i64 %t8044, ptr %v8045
  store i64 0, ptr %v8046
  br label %head8047
head8047:
  %t8050 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8051 = load i64, ptr %t8050
  %t8052 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8053 = load %List, ptr %t8052
  %t8054 = extractvalue %List %t8053, 0
  %t8055 = icmp slt i64 %t8051, %t8054
  store i1 %t8055, ptr %v8056
  br i1 %t8055, label %rhs8057, label %done8058
rhs8057:
  %t8059 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8060 = load i64, ptr %t8059
  %t8061 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8060)
  %t8062 = icmp sge i64 %t8061, 48
  store i1 %t8062, ptr %v8056
  br label %done8058
done8058:
  %t8063 = load i1, ptr %v8056
  store i1 %t8063, ptr %v8064
  br i1 %t8063, label %rhs8065, label %done8066
rhs8065:
  %t8067 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8068 = load i64, ptr %t8067
  %t8069 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8068)
  %t8070 = icmp sle i64 %t8069, 57
  store i1 %t8070, ptr %v8064
  br label %done8066
done8066:
  %t8071 = load i1, ptr %v8064
  br i1 %t8071, label %body8048, label %done8049
body8048:
  %t8072 = load i64, ptr %v8046
  %t8074 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t8072, i64 10)
  %t8073 = extractvalue { i64, i1 } %t8074, 0
  %t8075 = extractvalue { i64, i1 } %t8074, 1
  br i1 %t8075, label %szbad8076, label %szok8077
szbad8076:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok8077:
  %t8078 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8079 = load i64, ptr %t8078
  %t8080 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8079)
  %t8082 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t8080, i64 48)
  %t8081 = extractvalue { i64, i1 } %t8082, 0
  %t8083 = extractvalue { i64, i1 } %t8082, 1
  br i1 %t8083, label %szbad8084, label %szok8085
szbad8084:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok8085:
  %t8087 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8073, i64 %t8081)
  %t8086 = extractvalue { i64, i1 } %t8087, 0
  %t8088 = extractvalue { i64, i1 } %t8087, 1
  br i1 %t8088, label %szbad8089, label %szok8090
szbad8089:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8090:
  store i64 %t8086, ptr %v8046
  %t8091 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8092 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8093 = load i64, ptr %t8092
  %t8095 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8093, i64 1)
  %t8094 = extractvalue { i64, i1 } %t8095, 0
  %t8096 = extractvalue { i64, i1 } %t8095, 1
  br i1 %t8096, label %szbad8097, label %szok8098
szbad8097:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8098:
  store i64 %t8094, ptr %t8091
  %t8100 = load i64, ptr %v8046
  %t8101 = icmp sgt i64 %t8100, 1000000000
  br i1 %t8101, label %then8102, label %else8103
then8102:
  store i64 1000000000, ptr %v8046
  br label %endif8099
else8103:
  br label %endif8099
endif8099:
  br label %head8047
done8049:
  %t8105 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8106 = load i64, ptr %t8105
  %t8107 = load i64, ptr %v8045
  %t8108 = icmp eq i64 %t8106, %t8107
  br i1 %t8108, label %then8109, label %else8110
then8109:
  %t8111 = sub i64 0, 1
  ret i64 %t8111
else8110:
  br label %endif8104
endif8104:
  %t8112 = load i64, ptr %v8046
  ret i64 %t8112
}
define %"S.RN" @"nv.rp_rep"(ptr %a0) {
entry:
  %v8114 = alloca %"S.RN"
  %v8136 = alloca i64
  %v8137 = alloca i64
  %v8139 = alloca i64
  %v8183 = alloca i64
  %v8193 = alloca i64
  %v8194 = alloca i1
  %v8196 = alloca i64
  %v8200 = alloca i1
  %v8222 = alloca i1
  %v8228 = alloca i1
  %v8247 = alloca i64
  %v8275 = alloca i1
  %v8283 = alloca i1
  br label %start
start:
  %t8113 = call %"S.RN" @"nv.rp_atom"(ptr %a0)
  store %"S.RN" %t8113, ptr %v8114
  %t8116 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t8117 = load ptr, ptr %t8116
  %t8119 = call i32 @strcmp(ptr %t8117, ptr @.s2)
  %t8118 = icmp ne i32 %t8119, 0
  br i1 %t8118, label %then8120, label %else8121
then8120:
  %t8122 = load %"S.RN", ptr %v8114
  ret %"S.RN" %t8122
else8121:
  br label %endif8115
endif8115:
  %t8124 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8125 = load i64, ptr %t8124
  %t8126 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8127 = load %List, ptr %t8126
  %t8128 = extractvalue %List %t8127, 0
  %t8129 = icmp sge i64 %t8125, %t8128
  br i1 %t8129, label %then8130, label %else8131
then8130:
  %t8132 = load %"S.RN", ptr %v8114
  ret %"S.RN" %t8132
else8131:
  br label %endif8123
endif8123:
  %t8133 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8134 = load i64, ptr %t8133
  %t8135 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8134)
  store i64 %t8135, ptr %v8136
  store i64 0, ptr %v8137
  %t8138 = sub i64 0, 1
  store i64 %t8138, ptr %v8139
  %t8141 = load i64, ptr %v8136
  %t8142 = icmp eq i64 %t8141, 42
  br i1 %t8142, label %then8143, label %else8144
then8143:
  %t8145 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8146 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8147 = load i64, ptr %t8146
  %t8149 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8147, i64 1)
  %t8148 = extractvalue { i64, i1 } %t8149, 0
  %t8150 = extractvalue { i64, i1 } %t8149, 1
  br i1 %t8150, label %szbad8151, label %szok8152
szbad8151:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8152:
  store i64 %t8148, ptr %t8145
  br label %endif8140
else8144:
  %t8153 = load i64, ptr %v8136
  %t8154 = icmp eq i64 %t8153, 43
  br i1 %t8154, label %then8155, label %else8156
then8155:
  %t8157 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8158 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8159 = load i64, ptr %t8158
  %t8161 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8159, i64 1)
  %t8160 = extractvalue { i64, i1 } %t8161, 0
  %t8162 = extractvalue { i64, i1 } %t8161, 1
  br i1 %t8162, label %szbad8163, label %szok8164
szbad8163:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8164:
  store i64 %t8160, ptr %t8157
  store i64 1, ptr %v8137
  br label %endif8140
else8156:
  %t8165 = load i64, ptr %v8136
  %t8166 = icmp eq i64 %t8165, 63
  br i1 %t8166, label %then8167, label %else8168
then8167:
  %t8169 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8170 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8171 = load i64, ptr %t8170
  %t8173 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8171, i64 1)
  %t8172 = extractvalue { i64, i1 } %t8173, 0
  %t8174 = extractvalue { i64, i1 } %t8173, 1
  br i1 %t8174, label %szbad8175, label %szok8176
szbad8175:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8176:
  store i64 %t8172, ptr %t8169
  store i64 1, ptr %v8139
  br label %endif8140
else8168:
  %t8177 = load i64, ptr %v8136
  %t8178 = icmp eq i64 %t8177, 123
  br i1 %t8178, label %then8179, label %else8180
then8179:
  %t8181 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8182 = load i64, ptr %t8181
  store i64 %t8182, ptr %v8183
  %t8184 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8185 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8186 = load i64, ptr %t8185
  %t8188 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8186, i64 1)
  %t8187 = extractvalue { i64, i1 } %t8188, 0
  %t8189 = extractvalue { i64, i1 } %t8188, 1
  br i1 %t8189, label %szbad8190, label %szok8191
szbad8190:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8191:
  store i64 %t8187, ptr %t8184
  %t8192 = call i64 @"nv.rp_num"(ptr %a0)
  store i64 %t8192, ptr %v8193
  store i1 false, ptr %v8194
  %t8195 = sub i64 0, 1
  store i64 %t8195, ptr %v8196
  %t8198 = load i64, ptr %v8193
  %t8199 = icmp sge i64 %t8198, 0
  store i1 %t8199, ptr %v8200
  br i1 %t8199, label %rhs8201, label %done8202
rhs8201:
  %t8203 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8204 = load i64, ptr %t8203
  %t8205 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8204)
  %t8206 = icmp eq i64 %t8205, 125
  store i1 %t8206, ptr %v8200
  br label %done8202
done8202:
  %t8207 = load i1, ptr %v8200
  br i1 %t8207, label %then8208, label %else8209
then8208:
  %t8210 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8211 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8212 = load i64, ptr %t8211
  %t8214 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8212, i64 1)
  %t8213 = extractvalue { i64, i1 } %t8214, 0
  %t8215 = extractvalue { i64, i1 } %t8214, 1
  br i1 %t8215, label %szbad8216, label %szok8217
szbad8216:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8217:
  store i64 %t8213, ptr %t8210
  store i1 true, ptr %v8194
  %t8218 = load i64, ptr %v8193
  store i64 %t8218, ptr %v8196
  br label %endif8197
else8209:
  br label %endif8197
endif8197:
  %t8220 = load i1, ptr %v8194
  %t8221 = xor i1 %t8220, true
  store i1 %t8221, ptr %v8222
  br i1 %t8221, label %rhs8223, label %done8224
rhs8223:
  %t8225 = load i64, ptr %v8193
  %t8226 = icmp sge i64 %t8225, 0
  store i1 %t8226, ptr %v8222
  br label %done8224
done8224:
  %t8227 = load i1, ptr %v8222
  store i1 %t8227, ptr %v8228
  br i1 %t8227, label %rhs8229, label %done8230
rhs8229:
  %t8231 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8232 = load i64, ptr %t8231
  %t8233 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8232)
  %t8234 = icmp eq i64 %t8233, 44
  store i1 %t8234, ptr %v8228
  br label %done8230
done8230:
  %t8235 = load i1, ptr %v8228
  br i1 %t8235, label %then8236, label %else8237
then8236:
  %t8238 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8239 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8240 = load i64, ptr %t8239
  %t8242 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8240, i64 1)
  %t8241 = extractvalue { i64, i1 } %t8242, 0
  %t8243 = extractvalue { i64, i1 } %t8242, 1
  br i1 %t8243, label %szbad8244, label %szok8245
szbad8244:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8245:
  store i64 %t8241, ptr %t8238
  %t8246 = call i64 @"nv.rp_num"(ptr %a0)
  store i64 %t8246, ptr %v8247
  %t8249 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8250 = load i64, ptr %t8249
  %t8251 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8250)
  %t8252 = icmp eq i64 %t8251, 125
  br i1 %t8252, label %then8253, label %else8254
then8253:
  %t8255 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8256 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8257 = load i64, ptr %t8256
  %t8259 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8257, i64 1)
  %t8258 = extractvalue { i64, i1 } %t8259, 0
  %t8260 = extractvalue { i64, i1 } %t8259, 1
  br i1 %t8260, label %szbad8261, label %szok8262
szbad8261:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8262:
  store i64 %t8258, ptr %t8255
  store i1 true, ptr %v8194
  %t8263 = load i64, ptr %v8247
  store i64 %t8263, ptr %v8196
  br label %endif8248
else8254:
  br label %endif8248
endif8248:
  br label %endif8219
else8237:
  br label %endif8219
endif8219:
  %t8265 = load i1, ptr %v8194
  %t8266 = xor i1 %t8265, true
  br i1 %t8266, label %then8267, label %else8268
then8267:
  %t8269 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8270 = load i64, ptr %v8183
  store i64 %t8270, ptr %t8269
  %t8271 = load %"S.RN", ptr %v8114
  ret %"S.RN" %t8271
else8268:
  br label %endif8264
endif8264:
  %t8272 = load i64, ptr %v8193
  store i64 %t8272, ptr %v8137
  %t8273 = load i64, ptr %v8196
  store i64 %t8273, ptr %v8139
  br label %endif8140
else8180:
  %t8274 = load %"S.RN", ptr %v8114
  ret %"S.RN" %t8274
endif8140:
  store i1 true, ptr %v8275
  %t8277 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8278 = load i64, ptr %t8277
  %t8279 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8280 = load %List, ptr %t8279
  %t8281 = extractvalue %List %t8280, 0
  %t8282 = icmp slt i64 %t8278, %t8281
  store i1 %t8282, ptr %v8283
  br i1 %t8282, label %rhs8284, label %done8285
rhs8284:
  %t8286 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8287 = load i64, ptr %t8286
  %t8288 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8287)
  %t8289 = icmp eq i64 %t8288, 63
  store i1 %t8289, ptr %v8283
  br label %done8285
done8285:
  %t8290 = load i1, ptr %v8283
  br i1 %t8290, label %then8291, label %else8292
then8291:
  %t8293 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8294 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8295 = load i64, ptr %t8294
  %t8297 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8295, i64 1)
  %t8296 = extractvalue { i64, i1 } %t8297, 0
  %t8298 = extractvalue { i64, i1 } %t8297, 1
  br i1 %t8298, label %szbad8299, label %szok8300
szbad8299:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8300:
  store i64 %t8296, ptr %t8293
  store i1 false, ptr %v8275
  br label %endif8276
else8292:
  br label %endif8276
endif8276:
  %t8301 = insertvalue %"S.RN" undef, i32 8, 0
  %t8302 = load %"S.RN", ptr %v8114
  %t8304 = call ptr @nv_gc_malloc(i64 ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64))
  store %"S.RN" %t8302, ptr %t8304
  %t8303 = insertvalue %"S.RN" %t8301, ptr %t8304, 6
  %t8305 = load i64, ptr %v8137
  %t8306 = insertvalue %"S.RN" %t8303, i64 %t8305, 7
  %t8307 = load i64, ptr %v8139
  %t8308 = insertvalue %"S.RN" %t8306, i64 %t8307, 8
  %t8309 = load i1, ptr %v8275
  %t8310 = insertvalue %"S.RN" %t8308, i1 %t8309, 9
  ret %"S.RN" %t8310
}
define %"S.RN" @"nv.rp_atom"(ptr %a0) {
entry:
  %v8314 = alloca i64
  %v8328 = alloca i1
  %v8334 = alloca i1
  %v8357 = alloca i64
  %v8373 = alloca %"S.RN"
  %v8414 = alloca i1
  %v8430 = alloca %List
  %v8431 = alloca i1
  %v8448 = alloca i64
  %v8460 = alloca i1
  %v8469 = alloca i64
  %v8491 = alloca i64
  %v8502 = alloca %List
  %v8507 = alloca i1
  %v8513 = alloca i1
  %v8519 = alloca i1
  %v8536 = alloca i1
  %v8549 = alloca i1
  %v8572 = alloca i64
  %v8627 = alloca i64
  %v8629 = alloca i64
  %v8631 = alloca i64
  %v8633 = alloca i64
  %v8661 = alloca i1
  %v8667 = alloca i1
  %v8729 = alloca i1
  %v8735 = alloca i1
  br label %start
start:
  %t8311 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8312 = load i64, ptr %t8311
  %t8313 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8312)
  store i64 %t8313, ptr %v8314
  %t8315 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8316 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8317 = load i64, ptr %t8316
  %t8319 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8317, i64 1)
  %t8318 = extractvalue { i64, i1 } %t8319, 0
  %t8320 = extractvalue { i64, i1 } %t8319, 1
  br i1 %t8320, label %szbad8321, label %szok8322
szbad8321:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8322:
  store i64 %t8318, ptr %t8315
  %t8324 = load i64, ptr %v8314
  %t8325 = icmp eq i64 %t8324, 40
  br i1 %t8325, label %then8326, label %else8327
then8326:
  store i1 true, ptr %v8328
  %t8330 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8331 = load i64, ptr %t8330
  %t8332 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8331)
  %t8333 = icmp eq i64 %t8332, 63
  store i1 %t8333, ptr %v8334
  br i1 %t8333, label %rhs8335, label %done8336
rhs8335:
  %t8337 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8338 = load i64, ptr %t8337
  %t8340 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8338, i64 1)
  %t8339 = extractvalue { i64, i1 } %t8340, 0
  %t8341 = extractvalue { i64, i1 } %t8340, 1
  br i1 %t8341, label %szbad8342, label %szok8343
szbad8342:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8343:
  %t8344 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8339)
  %t8345 = icmp eq i64 %t8344, 58
  store i1 %t8345, ptr %v8334
  br label %done8336
done8336:
  %t8346 = load i1, ptr %v8334
  br i1 %t8346, label %then8347, label %else8348
then8347:
  %t8349 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8350 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8351 = load i64, ptr %t8350
  %t8353 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8351, i64 2)
  %t8352 = extractvalue { i64, i1 } %t8353, 0
  %t8354 = extractvalue { i64, i1 } %t8353, 1
  br i1 %t8354, label %szbad8355, label %szok8356
szbad8355:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8356:
  store i64 %t8352, ptr %t8349
  store i1 false, ptr %v8328
  br label %endif8329
else8348:
  br label %endif8329
endif8329:
  store i64 0, ptr %v8357
  %t8359 = load i1, ptr %v8328
  br i1 %t8359, label %then8360, label %else8361
then8360:
  %t8362 = getelementptr %"S.RP", ptr %a0, i32 0, i32 2
  %t8363 = getelementptr %"S.RP", ptr %a0, i32 0, i32 2
  %t8364 = load i64, ptr %t8363
  %t8366 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8364, i64 1)
  %t8365 = extractvalue { i64, i1 } %t8366, 0
  %t8367 = extractvalue { i64, i1 } %t8366, 1
  br i1 %t8367, label %szbad8368, label %szok8369
szbad8368:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8369:
  store i64 %t8365, ptr %t8362
  %t8370 = getelementptr %"S.RP", ptr %a0, i32 0, i32 2
  %t8371 = load i64, ptr %t8370
  store i64 %t8371, ptr %v8357
  br label %endif8358
else8361:
  br label %endif8358
endif8358:
  %t8372 = call %"S.RN" @"nv.rp_alt"(ptr %a0)
  store %"S.RN" %t8372, ptr %v8373
  %t8375 = getelementptr %"S.RP", ptr %a0, i32 0, i32 3
  %t8376 = load ptr, ptr %t8375
  %t8378 = call i32 @strcmp(ptr %t8376, ptr @.s2)
  %t8377 = icmp ne i32 %t8378, 0
  br i1 %t8377, label %then8379, label %else8380
then8379:
  %t8381 = load %"S.RN", ptr %v8373
  ret %"S.RN" %t8381
else8380:
  br label %endif8374
endif8374:
  %t8383 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8384 = load i64, ptr %t8383
  %t8385 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8384)
  %t8386 = icmp ne i64 %t8385, 41
  br i1 %t8386, label %then8387, label %else8388
then8387:
  call void @"nv.rp_fail"(ptr %a0, ptr @.s244)
  %t8389 = load %"S.RN", ptr %v8373
  ret %"S.RN" %t8389
else8388:
  br label %endif8382
endif8382:
  %t8390 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8391 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8392 = load i64, ptr %t8391
  %t8394 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8392, i64 1)
  %t8393 = extractvalue { i64, i1 } %t8394, 0
  %t8395 = extractvalue { i64, i1 } %t8394, 1
  br i1 %t8395, label %szbad8396, label %szok8397
szbad8396:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8397:
  store i64 %t8393, ptr %t8390
  %t8399 = load i1, ptr %v8328
  br i1 %t8399, label %then8400, label %else8401
then8400:
  %t8402 = insertvalue %"S.RN" undef, i32 9, 0
  %t8403 = load %"S.RN", ptr %v8373
  %t8405 = call ptr @nv_gc_malloc(i64 ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64))
  store %"S.RN" %t8403, ptr %t8405
  %t8404 = insertvalue %"S.RN" %t8402, ptr %t8405, 10
  %t8406 = load i64, ptr %v8357
  %t8407 = insertvalue %"S.RN" %t8404, i64 %t8406, 11
  ret %"S.RN" %t8407
else8401:
  br label %endif8398
endif8398:
  %t8408 = load %"S.RN", ptr %v8373
  ret %"S.RN" %t8408
else8327:
  br label %endif8323
endif8323:
  %t8410 = load i64, ptr %v8314
  %t8411 = icmp eq i64 %t8410, 91
  br i1 %t8411, label %then8412, label %else8413
then8412:
  store i1 false, ptr %v8414
  %t8416 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8417 = load i64, ptr %t8416
  %t8418 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8417)
  %t8419 = icmp eq i64 %t8418, 94
  br i1 %t8419, label %then8420, label %else8421
then8420:
  store i1 true, ptr %v8414
  %t8422 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8423 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8424 = load i64, ptr %t8423
  %t8426 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8424, i64 1)
  %t8425 = extractvalue { i64, i1 } %t8426, 0
  %t8427 = extractvalue { i64, i1 } %t8426, 1
  br i1 %t8427, label %szbad8428, label %szok8429
szbad8428:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8429:
  store i64 %t8425, ptr %t8422
  br label %endif8415
else8421:
  br label %endif8415
endif8415:
  store %List zeroinitializer, ptr %v8430
  store i1 true, ptr %v8431
  br label %head8432
head8432:
  br i1 true, label %body8433, label %done8434
body8433:
  %t8436 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8437 = load i64, ptr %t8436
  %t8438 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8439 = load %List, ptr %t8438
  %t8440 = extractvalue %List %t8439, 0
  %t8441 = icmp sge i64 %t8437, %t8440
  br i1 %t8441, label %then8442, label %else8443
then8442:
  call void @"nv.rp_fail"(ptr %a0, ptr @.s245)
  %t8444 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8444
else8443:
  br label %endif8435
endif8435:
  %t8445 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8446 = load i64, ptr %t8445
  %t8447 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8446)
  store i64 %t8447, ptr %v8448
  %t8449 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8450 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8451 = load i64, ptr %t8450
  %t8453 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8451, i64 1)
  %t8452 = extractvalue { i64, i1 } %t8453, 0
  %t8454 = extractvalue { i64, i1 } %t8453, 1
  br i1 %t8454, label %szbad8455, label %szok8456
szbad8455:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8456:
  store i64 %t8452, ptr %t8449
  %t8458 = load i64, ptr %v8448
  %t8459 = icmp eq i64 %t8458, 93
  store i1 %t8459, ptr %v8460
  br i1 %t8459, label %rhs8461, label %done8462
rhs8461:
  %t8463 = load i1, ptr %v8431
  %t8464 = xor i1 %t8463, true
  store i1 %t8464, ptr %v8460
  br label %done8462
done8462:
  %t8465 = load i1, ptr %v8460
  br i1 %t8465, label %then8466, label %else8467
then8466:
  br label %done8434
else8467:
  br label %endif8457
endif8457:
  store i1 false, ptr %v8431
  %t8468 = load i64, ptr %v8448
  store i64 %t8468, ptr %v8469
  %t8471 = load i64, ptr %v8448
  %t8472 = icmp eq i64 %t8471, 92
  br i1 %t8472, label %then8473, label %else8474
then8473:
  %t8476 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8477 = load i64, ptr %t8476
  %t8478 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8479 = load %List, ptr %t8478
  %t8480 = extractvalue %List %t8479, 0
  %t8481 = icmp sge i64 %t8477, %t8480
  br i1 %t8481, label %then8482, label %else8483
then8482:
  %t8484 = call ptr @"nv.j_bs"()
  %t8485 = call ptr @__niv_cat(ptr @.s246, ptr %t8484)
  %t8486 = call ptr @__niv_cat(ptr %t8485, ptr @.s247)
  call void @"nv.rp_fail"(ptr %a0, ptr %t8486)
  %t8487 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8487
else8483:
  br label %endif8475
endif8475:
  %t8488 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8489 = load i64, ptr %t8488
  %t8490 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8489)
  store i64 %t8490, ptr %v8491
  %t8492 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8493 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8494 = load i64, ptr %t8493
  %t8496 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8494, i64 1)
  %t8495 = extractvalue { i64, i1 } %t8496, 0
  %t8497 = extractvalue { i64, i1 } %t8496, 1
  br i1 %t8497, label %szbad8498, label %szok8499
szbad8498:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8499:
  store i64 %t8495, ptr %t8492
  %t8500 = load i64, ptr %v8491
  %t8501 = call %List @"nv.rp_short"(i64 %t8500)
  store %List %t8501, ptr %v8502
  %t8504 = load %List, ptr %v8502
  %t8505 = extractvalue %List %t8504, 0
  %t8506 = icmp sgt i64 %t8505, 0
  store i1 %t8506, ptr %v8507
  br i1 %t8506, label %rhs8508, label %done8509
rhs8508:
  %t8510 = load i64, ptr %v8491
  %t8511 = icmp ne i64 %t8510, 68
  store i1 %t8511, ptr %v8507
  br label %done8509
done8509:
  %t8512 = load i1, ptr %v8507
  store i1 %t8512, ptr %v8513
  br i1 %t8512, label %rhs8514, label %done8515
rhs8514:
  %t8516 = load i64, ptr %v8491
  %t8517 = icmp ne i64 %t8516, 87
  store i1 %t8517, ptr %v8513
  br label %done8515
done8515:
  %t8518 = load i1, ptr %v8513
  store i1 %t8518, ptr %v8519
  br i1 %t8518, label %rhs8520, label %done8521
rhs8520:
  %t8522 = load i64, ptr %v8491
  %t8523 = icmp ne i64 %t8522, 83
  store i1 %t8523, ptr %v8519
  br label %done8521
done8521:
  %t8524 = load i1, ptr %v8519
  br i1 %t8524, label %then8525, label %else8526
then8525:
  %t8527 = load %List, ptr %v8502
  %t8528 = call %List @"clone.List_of_Int"(%List %t8527)
  call void @__niv_extend(ptr %v8430, %List %t8528, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %head8432
else8526:
  br label %endif8503
endif8503:
  %t8529 = load i64, ptr %v8491
  %t8530 = call i64 @"nv.rp_esc"(i64 %t8529)
  store i64 %t8530, ptr %v8469
  br label %endif8470
else8474:
  br label %endif8470
endif8470:
  %t8532 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8533 = load i64, ptr %t8532
  %t8534 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8533)
  %t8535 = icmp eq i64 %t8534, 45
  store i1 %t8535, ptr %v8536
  br i1 %t8535, label %rhs8537, label %done8538
rhs8537:
  %t8539 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8540 = load i64, ptr %t8539
  %t8542 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8540, i64 1)
  %t8541 = extractvalue { i64, i1 } %t8542, 0
  %t8543 = extractvalue { i64, i1 } %t8542, 1
  br i1 %t8543, label %szbad8544, label %szok8545
szbad8544:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8545:
  %t8546 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8541)
  %t8547 = icmp sge i64 %t8546, 0
  store i1 %t8547, ptr %v8536
  br label %done8538
done8538:
  %t8548 = load i1, ptr %v8536
  store i1 %t8548, ptr %v8549
  br i1 %t8548, label %rhs8550, label %done8551
rhs8550:
  %t8552 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8553 = load i64, ptr %t8552
  %t8555 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8553, i64 1)
  %t8554 = extractvalue { i64, i1 } %t8555, 0
  %t8556 = extractvalue { i64, i1 } %t8555, 1
  br i1 %t8556, label %szbad8557, label %szok8558
szbad8557:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8558:
  %t8559 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8554)
  %t8560 = icmp ne i64 %t8559, 93
  store i1 %t8560, ptr %v8549
  br label %done8551
done8551:
  %t8561 = load i1, ptr %v8549
  br i1 %t8561, label %then8562, label %else8563
then8562:
  %t8564 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8565 = load i64, ptr %t8564
  %t8567 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8565, i64 1)
  %t8566 = extractvalue { i64, i1 } %t8567, 0
  %t8568 = extractvalue { i64, i1 } %t8567, 1
  br i1 %t8568, label %szbad8569, label %szok8570
szbad8569:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8570:
  %t8571 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8566)
  store i64 %t8571, ptr %v8572
  %t8573 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8574 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8575 = load i64, ptr %t8574
  %t8577 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8575, i64 2)
  %t8576 = extractvalue { i64, i1 } %t8577, 0
  %t8578 = extractvalue { i64, i1 } %t8577, 1
  br i1 %t8578, label %szbad8579, label %szok8580
szbad8579:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8580:
  store i64 %t8576, ptr %t8573
  %t8582 = load i64, ptr %v8572
  %t8583 = icmp eq i64 %t8582, 92
  br i1 %t8583, label %then8584, label %else8585
then8584:
  %t8587 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8588 = load i64, ptr %t8587
  %t8589 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8590 = load %List, ptr %t8589
  %t8591 = extractvalue %List %t8590, 0
  %t8592 = icmp sge i64 %t8588, %t8591
  br i1 %t8592, label %then8593, label %else8594
then8593:
  %t8595 = call ptr @"nv.j_bs"()
  %t8596 = call ptr @__niv_cat(ptr @.s246, ptr %t8595)
  %t8597 = call ptr @__niv_cat(ptr %t8596, ptr @.s247)
  call void @"nv.rp_fail"(ptr %a0, ptr %t8597)
  %t8598 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8598
else8594:
  br label %endif8586
endif8586:
  %t8599 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8600 = load i64, ptr %t8599
  %t8601 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8600)
  %t8602 = call i64 @"nv.rp_esc"(i64 %t8601)
  store i64 %t8602, ptr %v8572
  %t8603 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8604 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8605 = load i64, ptr %t8604
  %t8607 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8605, i64 1)
  %t8606 = extractvalue { i64, i1 } %t8607, 0
  %t8608 = extractvalue { i64, i1 } %t8607, 1
  br i1 %t8608, label %szbad8609, label %szok8610
szbad8609:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8610:
  store i64 %t8606, ptr %t8603
  br label %endif8581
else8585:
  br label %endif8581
endif8581:
  %t8612 = load i64, ptr %v8572
  %t8613 = load i64, ptr %v8469
  %t8614 = icmp slt i64 %t8612, %t8613
  br i1 %t8614, label %then8615, label %else8616
then8615:
  %t8617 = load i64, ptr %v8469
  %t8618 = call ptr @"nv.rp_chr"(i64 %t8617)
  %t8619 = call ptr @__niv_cat(ptr @.s248, ptr %t8618)
  %t8620 = call ptr @__niv_cat(ptr %t8619, ptr @.s67)
  %t8621 = load i64, ptr %v8572
  %t8622 = call ptr @"nv.rp_chr"(i64 %t8621)
  %t8623 = call ptr @__niv_cat(ptr %t8620, ptr %t8622)
  %t8624 = call ptr @__niv_cat(ptr %t8623, ptr @.s249)
  call void @"nv.rp_fail"(ptr %a0, ptr %t8624)
  %t8625 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8625
else8616:
  br label %endif8611
endif8611:
  %t8626 = load i64, ptr %v8469
  store i64 %t8626, ptr %v8627
  call void @__niv_push(ptr %v8430, ptr %v8627, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8628 = load i64, ptr %v8572
  store i64 %t8628, ptr %v8629
  call void @__niv_push(ptr %v8430, ptr %v8629, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif8531
else8563:
  %t8630 = load i64, ptr %v8469
  store i64 %t8630, ptr %v8631
  call void @__niv_push(ptr %v8430, ptr %v8631, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8632 = load i64, ptr %v8469
  store i64 %t8632, ptr %v8633
  call void @__niv_push(ptr %v8430, ptr %v8633, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif8531
endif8531:
  br label %head8432
done8434:
  %t8634 = insertvalue %"S.RN" undef, i32 2, 0
  %t8635 = load %List, ptr %v8430
  %t8636 = call %List @"clone.List_of_Int"(%List %t8635)
  %t8637 = insertvalue %"S.RN" %t8634, %List %t8636, 2
  %t8638 = load i1, ptr %v8414
  %t8639 = insertvalue %"S.RN" %t8637, i1 %t8638, 3
  ret %"S.RN" %t8639
else8413:
  br label %endif8409
endif8409:
  %t8641 = load i64, ptr %v8314
  %t8642 = icmp eq i64 %t8641, 46
  br i1 %t8642, label %then8643, label %else8644
then8643:
  %t8645 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8645
else8644:
  br label %endif8640
endif8640:
  %t8647 = load i64, ptr %v8314
  %t8648 = icmp eq i64 %t8647, 94
  br i1 %t8648, label %then8649, label %else8650
then8649:
  %t8651 = insertvalue %"S.RN" undef, i32 3, 0
  ret %"S.RN" %t8651
else8650:
  br label %endif8646
endif8646:
  %t8653 = load i64, ptr %v8314
  %t8654 = icmp eq i64 %t8653, 36
  br i1 %t8654, label %then8655, label %else8656
then8655:
  %t8657 = insertvalue %"S.RN" undef, i32 4, 0
  ret %"S.RN" %t8657
else8656:
  br label %endif8652
endif8652:
  %t8659 = load i64, ptr %v8314
  %t8660 = icmp eq i64 %t8659, 42
  store i1 %t8660, ptr %v8661
  br i1 %t8660, label %done8663, label %rhs8662
rhs8662:
  %t8664 = load i64, ptr %v8314
  %t8665 = icmp eq i64 %t8664, 43
  store i1 %t8665, ptr %v8661
  br label %done8663
done8663:
  %t8666 = load i1, ptr %v8661
  store i1 %t8666, ptr %v8667
  br i1 %t8666, label %done8669, label %rhs8668
rhs8668:
  %t8670 = load i64, ptr %v8314
  %t8671 = icmp eq i64 %t8670, 63
  store i1 %t8671, ptr %v8667
  br label %done8669
done8669:
  %t8672 = load i1, ptr %v8667
  br i1 %t8672, label %then8673, label %else8674
then8673:
  %t8675 = load i64, ptr %v8314
  %t8676 = call ptr @"nv.rp_chr"(i64 %t8675)
  %t8677 = call ptr @__niv_cat(ptr @.s63, ptr %t8676)
  %t8678 = call ptr @__niv_cat(ptr %t8677, ptr @.s250)
  call void @"nv.rp_fail"(ptr %a0, ptr %t8678)
  %t8679 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8679
else8674:
  br label %endif8658
endif8658:
  %t8681 = load i64, ptr %v8314
  %t8682 = icmp eq i64 %t8681, 92
  br i1 %t8682, label %then8683, label %else8684
then8683:
  %t8686 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8687 = load i64, ptr %t8686
  %t8688 = getelementptr %"S.RP", ptr %a0, i32 0, i32 0
  %t8689 = load %List, ptr %t8688
  %t8690 = extractvalue %List %t8689, 0
  %t8691 = icmp sge i64 %t8687, %t8690
  br i1 %t8691, label %then8692, label %else8693
then8692:
  %t8694 = call ptr @"nv.j_bs"()
  %t8695 = call ptr @__niv_cat(ptr @.s246, ptr %t8694)
  %t8696 = call ptr @__niv_cat(ptr %t8695, ptr @.s247)
  call void @"nv.rp_fail"(ptr %a0, ptr %t8696)
  %t8697 = insertvalue %"S.RN" undef, i32 1, 0
  ret %"S.RN" %t8697
else8693:
  br label %endif8685
endif8685:
  %t8698 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8699 = load i64, ptr %t8698
  %t8700 = call i64 @"nv.rp_code"(ptr %a0, i64 %t8699)
  store i64 %t8700, ptr %v8491
  %t8701 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8702 = getelementptr %"S.RP", ptr %a0, i32 0, i32 1
  %t8703 = load i64, ptr %t8702
  %t8705 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8703, i64 1)
  %t8704 = extractvalue { i64, i1 } %t8705, 0
  %t8706 = extractvalue { i64, i1 } %t8705, 1
  br i1 %t8706, label %szbad8707, label %szok8708
szbad8707:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8708:
  store i64 %t8704, ptr %t8701
  %t8710 = load i64, ptr %v8491
  %t8711 = icmp eq i64 %t8710, 98
  br i1 %t8711, label %then8712, label %else8713
then8712:
  %t8714 = insertvalue %"S.RN" undef, i32 5, 0
  ret %"S.RN" %t8714
else8713:
  br label %endif8709
endif8709:
  %t8715 = load i64, ptr %v8491
  %t8716 = call %List @"nv.rp_short"(i64 %t8715)
  store %List %t8716, ptr %v8502
  %t8718 = load %List, ptr %v8502
  %t8719 = extractvalue %List %t8718, 0
  %t8720 = icmp sgt i64 %t8719, 0
  br i1 %t8720, label %then8721, label %else8722
then8721:
  %t8723 = insertvalue %"S.RN" undef, i32 2, 0
  %t8724 = load %List, ptr %v8502
  %t8725 = call %List @"clone.List_of_Int"(%List %t8724)
  %t8726 = insertvalue %"S.RN" %t8723, %List %t8725, 2
  %t8727 = load i64, ptr %v8491
  %t8728 = icmp eq i64 %t8727, 68
  store i1 %t8728, ptr %v8729
  br i1 %t8728, label %done8731, label %rhs8730
rhs8730:
  %t8732 = load i64, ptr %v8491
  %t8733 = icmp eq i64 %t8732, 87
  store i1 %t8733, ptr %v8729
  br label %done8731
done8731:
  %t8734 = load i1, ptr %v8729
  store i1 %t8734, ptr %v8735
  br i1 %t8734, label %done8737, label %rhs8736
rhs8736:
  %t8738 = load i64, ptr %v8491
  %t8739 = icmp eq i64 %t8738, 83
  store i1 %t8739, ptr %v8735
  br label %done8737
done8737:
  %t8740 = load i1, ptr %v8735
  %t8741 = insertvalue %"S.RN" %t8726, i1 %t8740, 3
  ret %"S.RN" %t8741
else8722:
  br label %endif8717
endif8717:
  %t8742 = insertvalue %"S.RN" undef, i32 0, 0
  %t8743 = load i64, ptr %v8491
  %t8744 = call i64 @"nv.rp_esc"(i64 %t8743)
  %t8745 = insertvalue %"S.RN" %t8742, i64 %t8744, 1
  ret %"S.RN" %t8745
else8684:
  br label %endif8680
endif8680:
  %t8746 = insertvalue %"S.RN" undef, i32 0, 0
  %t8747 = load i64, ptr %v8314
  %t8748 = insertvalue %"S.RN" %t8746, i64 %t8747, 1
  ret %"S.RN" %t8748
}
define i64 @"nv.pg_emit"(ptr %a0, i64 %a1, i64 %a2, i64 %a3, i64 %a4) {
entry:
  %v8749 = alloca i64
  %v8750 = alloca i64
  %v8751 = alloca i64
  %v8752 = alloca i64
  %v8756 = alloca i64
  %v8759 = alloca i64
  %v8762 = alloca i64
  %v8765 = alloca i64
  %v8768 = alloca i64
  store i64 %a1, ptr %v8749
  store i64 %a2, ptr %v8750
  store i64 %a3, ptr %v8751
  store i64 %a4, ptr %v8752
  br label %start
start:
  %t8753 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t8754 = load %List, ptr %t8753
  %t8755 = extractvalue %List %t8754, 0
  store i64 %t8755, ptr %v8756
  %t8757 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t8758 = load i64, ptr %v8749
  store i64 %t8758, ptr %v8759
  call void @__niv_push(ptr %t8757, ptr %v8759, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8760 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t8761 = load i64, ptr %v8750
  store i64 %t8761, ptr %v8762
  call void @__niv_push(ptr %t8760, ptr %v8762, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8763 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t8764 = load i64, ptr %v8751
  store i64 %t8764, ptr %v8765
  call void @__niv_push(ptr %t8763, ptr %v8765, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8766 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 3
  %t8767 = load i64, ptr %v8752
  store i64 %t8767, ptr %v8768
  call void @__niv_push(ptr %t8766, ptr %v8768, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8769 = load i64, ptr %v8756
  ret i64 %t8769
}
define void @"nv.pg_comp"(ptr %a0, %"S.RN" %a1) {
entry:
  %v8770 = alloca %"S.RN"
  %v8778 = alloca i64
  %v8796 = alloca %List
  %v8798 = alloca i1
  %v8802 = alloca i64
  %v8806 = alloca i64
  %v8848 = alloca %List
  %v8853 = alloca i64
  %v8862 = alloca %"S.RN"
  %v8873 = alloca %List
  %v8875 = alloca %List
  %v8878 = alloca i64
  %v8879 = alloca i64
  %v8900 = alloca i64
  %v8925 = alloca i64
  %v8927 = alloca i64
  %v8953 = alloca i64
  %v8962 = alloca i64
  %v8985 = alloca %"S.RN"
  %v8988 = alloca %"S.RN"
  %v8989 = alloca i64
  %v9018 = alloca %"S.RN"
  %v9023 = alloca %"S.RN"
  %v9024 = alloca i64
  %v9025 = alloca i64
  %v9026 = alloca i1
  %v9028 = alloca i64
  %v9029 = alloca i64
  %v9047 = alloca i64
  %v9057 = alloca i64
  %v9123 = alloca %List
  %v9131 = alloca i64
  %v9132 = alloca i64
  %v9152 = alloca i64
  %v9163 = alloca i64
  %v9172 = alloca i64
  store %"S.RN" %a1, ptr %v8770
  br label %start
start:
  %t8771 = load %"S.RN", ptr %v8770
  %t8775 = extractvalue %"S.RN" %t8771, 0
  %t8776 = icmp eq i32 %t8775, 0
  %t8777 = extractvalue %"S.RN" %t8771, 1
  br i1 %t8776, label %mbody8773, label %mnext8774
mbody8773:
  store i64 %t8777, ptr %v8778
  %t8779 = load i64, ptr %v8778
  %t8780 = call i64 @"nv.pg_emit"(ptr %a0, i64 0, i64 %t8779, i64 0, i64 0)
  ret void
mnext8774:
  br label %mend8772
mend8772:
  %t8781 = load %"S.RN", ptr %v8770
  %t8785 = extractvalue %"S.RN" %t8781, 0
  %t8786 = icmp eq i32 %t8785, 1
  br i1 %t8786, label %mbody8783, label %mnext8784
mbody8783:
  %t8787 = call i64 @"nv.pg_emit"(ptr %a0, i64 1, i64 0, i64 0, i64 0)
  ret void
mnext8784:
  br label %mend8782
mend8782:
  %t8788 = load %"S.RN", ptr %v8770
  %t8792 = extractvalue %"S.RN" %t8788, 0
  %t8793 = icmp eq i32 %t8792, 2
  %t8794 = extractvalue %"S.RN" %t8788, 2
  %t8795 = extractvalue %"S.RN" %t8788, 3
  br i1 %t8793, label %mbody8790, label %mnext8791
mbody8790:
  %t8797 = call %List @"clone.List_of_Int"(%List %t8794)
  store %List %t8797, ptr %v8796
  store i1 %t8795, ptr %v8798
  %t8799 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 4
  %t8800 = load %List, ptr %t8799
  %t8801 = extractvalue %List %t8800, 0
  store i64 %t8801, ptr %v8802
  %t8803 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 4
  %t8804 = load %List, ptr %v8796
  %t8805 = call %List @"clone.List_of_Int"(%List %t8804)
  call void @__niv_extend(ptr %t8803, %List %t8805, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  store i64 0, ptr %v8806
  %t8808 = load i1, ptr %v8798
  br i1 %t8808, label %then8809, label %else8810
then8809:
  store i64 1, ptr %v8806
  br label %endif8807
else8810:
  br label %endif8807
endif8807:
  %t8811 = load i64, ptr %v8802
  %t8812 = load %List, ptr %v8796
  %t8813 = extractvalue %List %t8812, 0
  %t8815 = icmp eq i64 2, 0
  br i1 %t8815, label %div08816, label %divok8817
div08816:
  call void @__niv_div0()
  unreachable
divok8817:
  %t8814 = sdiv i64 %t8813, 2
  %t8818 = load i64, ptr %v8806
  %t8819 = call i64 @"nv.pg_emit"(ptr %a0, i64 2, i64 %t8811, i64 %t8814, i64 %t8818)
  ret void
mnext8791:
  br label %mend8789
mend8789:
  %t8820 = load %"S.RN", ptr %v8770
  %t8824 = extractvalue %"S.RN" %t8820, 0
  %t8825 = icmp eq i32 %t8824, 3
  br i1 %t8825, label %mbody8822, label %mnext8823
mbody8822:
  %t8826 = call i64 @"nv.pg_emit"(ptr %a0, i64 3, i64 0, i64 0, i64 0)
  ret void
mnext8823:
  br label %mend8821
mend8821:
  %t8827 = load %"S.RN", ptr %v8770
  %t8831 = extractvalue %"S.RN" %t8827, 0
  %t8832 = icmp eq i32 %t8831, 4
  br i1 %t8832, label %mbody8829, label %mnext8830
mbody8829:
  %t8833 = call i64 @"nv.pg_emit"(ptr %a0, i64 4, i64 0, i64 0, i64 0)
  ret void
mnext8830:
  br label %mend8828
mend8828:
  %t8834 = load %"S.RN", ptr %v8770
  %t8838 = extractvalue %"S.RN" %t8834, 0
  %t8839 = icmp eq i32 %t8838, 5
  br i1 %t8839, label %mbody8836, label %mnext8837
mbody8836:
  %t8840 = call i64 @"nv.pg_emit"(ptr %a0, i64 5, i64 0, i64 0, i64 0)
  ret void
mnext8837:
  br label %mend8835
mend8835:
  %t8841 = load %"S.RN", ptr %v8770
  %t8845 = extractvalue %"S.RN" %t8841, 0
  %t8846 = icmp eq i32 %t8845, 6
  %t8847 = extractvalue %"S.RN" %t8841, 4
  br i1 %t8846, label %mbody8843, label %mnext8844
mbody8843:
  %t8849 = call %List @"clone.List_of_RN"(%List %t8847)
  store %List %t8849, ptr %v8848
  %t8850 = load %List, ptr %v8848
  %t8851 = extractvalue %List %t8850, 0
  %t8852 = extractvalue %List %t8850, 2
  store i64 0, ptr %v8853
  br label %fhead8854
fhead8854:
  %t8858 = load i64, ptr %v8853
  %t8859 = icmp slt i64 %t8858, %t8851
  br i1 %t8859, label %fbody8855, label %fdone8857
fbody8855:
  %t8860 = getelementptr %"S.RN", ptr %t8852, i64 %t8858
  %t8861 = load %"S.RN", ptr %t8860
  store %"S.RN" %t8861, ptr %v8862
  %t8863 = load %"S.RN", ptr %v8862
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t8863)
  br label %fstep8856
fstep8856:
  %t8864 = load i64, ptr %v8853
  %t8865 = add i64 %t8864, 1
  store i64 %t8865, ptr %v8853
  br label %fhead8854
fdone8857:
  ret void
mnext8844:
  br label %mend8842
mend8842:
  %t8866 = load %"S.RN", ptr %v8770
  %t8870 = extractvalue %"S.RN" %t8866, 0
  %t8871 = icmp eq i32 %t8870, 7
  %t8872 = extractvalue %"S.RN" %t8866, 5
  br i1 %t8871, label %mbody8868, label %mnext8869
mbody8868:
  %t8874 = call %List @"clone.List_of_RN"(%List %t8872)
  store %List %t8874, ptr %v8873
  store %List zeroinitializer, ptr %v8875
  %t8876 = load %List, ptr %v8873
  %t8877 = extractvalue %List %t8876, 0
  store i64 0, ptr %v8878
  store i64 %t8877, ptr %v8879
  br label %chead8880
chead8880:
  %t8884 = load i64, ptr %v8878
  %t8885 = load i64, ptr %v8879
  %t8886 = icmp slt i64 %t8884, %t8885
  br i1 %t8886, label %cbody8881, label %cdone8883
cbody8881:
  %t8888 = load i64, ptr %v8878
  %t8889 = load %List, ptr %v8873
  %t8890 = extractvalue %List %t8889, 0
  %t8892 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t8890, i64 1)
  %t8891 = extractvalue { i64, i1 } %t8892, 0
  %t8893 = extractvalue { i64, i1 } %t8892, 1
  br i1 %t8893, label %szbad8894, label %szok8895
szbad8894:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok8895:
  %t8896 = icmp slt i64 %t8888, %t8891
  br i1 %t8896, label %then8897, label %else8898
then8897:
  %t8899 = call i64 @"nv.pg_emit"(ptr %a0, i64 6, i64 0, i64 0, i64 0)
  store i64 %t8899, ptr %v8900
  %t8901 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t8902 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t8903 = load i64, ptr %v8900
  %t8904 = getelementptr %List, ptr %t8902, i32 0, i32 0
  %t8905 = load i64, ptr %t8904
  %t8906 = call i64 @__niv_idx(i64 %t8905, i64 %t8903, ptr @.s251)
  %t8907 = getelementptr %List, ptr %t8902, i32 0, i32 2
  %t8908 = load ptr, ptr %t8907
  %t8909 = getelementptr i64, ptr %t8908, i64 %t8906
  %t8910 = load i64, ptr %v8900
  %t8912 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8910, i64 1)
  %t8911 = extractvalue { i64, i1 } %t8912, 0
  %t8913 = extractvalue { i64, i1 } %t8912, 1
  br i1 %t8913, label %szbad8914, label %szok8915
szbad8914:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok8915:
  store i64 %t8911, ptr %t8909
  %t8916 = load i64, ptr %v8878
  %t8917 = getelementptr %List, ptr %v8873, i32 0, i32 0
  %t8918 = load i64, ptr %t8917
  %t8919 = call i64 @__niv_idx(i64 %t8918, i64 %t8916, ptr @.s196)
  %t8920 = getelementptr %List, ptr %v8873, i32 0, i32 2
  %t8921 = load ptr, ptr %t8920
  %t8922 = getelementptr %"S.RN", ptr %t8921, i64 %t8919
  %t8923 = load %"S.RN", ptr %t8922
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t8923)
  %t8924 = call i64 @"nv.pg_emit"(ptr %a0, i64 7, i64 0, i64 0, i64 0)
  store i64 %t8924, ptr %v8925
  %t8926 = load i64, ptr %v8925
  store i64 %t8926, ptr %v8927
  call void @__niv_push(ptr %v8875, ptr %v8927, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t8928 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t8929 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t8930 = load i64, ptr %v8900
  %t8931 = getelementptr %List, ptr %t8929, i32 0, i32 0
  %t8932 = load i64, ptr %t8931
  %t8933 = call i64 @__niv_idx(i64 %t8932, i64 %t8930, ptr @.s252)
  %t8934 = getelementptr %List, ptr %t8929, i32 0, i32 2
  %t8935 = load ptr, ptr %t8934
  %t8936 = getelementptr i64, ptr %t8935, i64 %t8933
  %t8937 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t8938 = load %List, ptr %t8937
  %t8939 = extractvalue %List %t8938, 0
  store i64 %t8939, ptr %t8936
  br label %endif8887
else8898:
  %t8940 = load i64, ptr %v8878
  %t8941 = getelementptr %List, ptr %v8873, i32 0, i32 0
  %t8942 = load i64, ptr %t8941
  %t8943 = call i64 @__niv_idx(i64 %t8942, i64 %t8940, ptr @.s196)
  %t8944 = getelementptr %List, ptr %v8873, i32 0, i32 2
  %t8945 = load ptr, ptr %t8944
  %t8946 = getelementptr %"S.RN", ptr %t8945, i64 %t8943
  %t8947 = load %"S.RN", ptr %t8946
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t8947)
  br label %endif8887
endif8887:
  br label %cstep8882
cstep8882:
  %t8948 = load i64, ptr %v8878
  %t8949 = add i64 %t8948, 1
  store i64 %t8949, ptr %v8878
  br label %chead8880
cdone8883:
  %t8950 = load %List, ptr %v8875
  %t8951 = extractvalue %List %t8950, 0
  %t8952 = extractvalue %List %t8950, 2
  store i64 0, ptr %v8953
  br label %fhead8954
fhead8954:
  %t8958 = load i64, ptr %v8953
  %t8959 = icmp slt i64 %t8958, %t8951
  br i1 %t8959, label %fbody8955, label %fdone8957
fbody8955:
  %t8960 = getelementptr i64, ptr %t8952, i64 %t8958
  %t8961 = load i64, ptr %t8960
  store i64 %t8961, ptr %v8962
  %t8963 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t8964 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t8965 = load i64, ptr %v8962
  %t8966 = getelementptr %List, ptr %t8964, i32 0, i32 0
  %t8967 = load i64, ptr %t8966
  %t8968 = call i64 @__niv_idx(i64 %t8967, i64 %t8965, ptr @.s251)
  %t8969 = getelementptr %List, ptr %t8964, i32 0, i32 2
  %t8970 = load ptr, ptr %t8969
  %t8971 = getelementptr i64, ptr %t8970, i64 %t8968
  %t8972 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t8973 = load %List, ptr %t8972
  %t8974 = extractvalue %List %t8973, 0
  store i64 %t8974, ptr %t8971
  br label %fstep8956
fstep8956:
  %t8975 = load i64, ptr %v8953
  %t8976 = add i64 %t8975, 1
  store i64 %t8976, ptr %v8953
  br label %fhead8954
fdone8957:
  ret void
mnext8869:
  br label %mend8867
mend8867:
  %t8977 = load %"S.RN", ptr %v8770
  %t8981 = extractvalue %"S.RN" %t8977, 0
  %t8982 = icmp eq i32 %t8981, 9
  %t8984 = extractvalue %"S.RN" %t8977, 10
  store %"S.RN" zeroinitializer, ptr %v8985
  %t8986 = select i1 %t8982, ptr %t8984, ptr %v8985
  %t8983 = load %"S.RN", ptr %t8986
  %t8987 = extractvalue %"S.RN" %t8977, 11
  br i1 %t8982, label %mbody8979, label %mnext8980
mbody8979:
  store %"S.RN" %t8983, ptr %v8988
  store i64 %t8987, ptr %v8989
  %t8990 = load i64, ptr %v8989
  %t8992 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t8990)
  %t8991 = extractvalue { i64, i1 } %t8992, 0
  %t8993 = extractvalue { i64, i1 } %t8992, 1
  br i1 %t8993, label %szbad8994, label %szok8995
szbad8994:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok8995:
  %t8996 = call i64 @"nv.pg_emit"(ptr %a0, i64 8, i64 %t8991, i64 0, i64 0)
  %t8997 = load %"S.RN", ptr %v8988
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t8997)
  %t8998 = load i64, ptr %v8989
  %t9000 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t8998)
  %t8999 = extractvalue { i64, i1 } %t9000, 0
  %t9001 = extractvalue { i64, i1 } %t9000, 1
  br i1 %t9001, label %szbad9002, label %szok9003
szbad9002:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok9003:
  %t9005 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t8999, i64 1)
  %t9004 = extractvalue { i64, i1 } %t9005, 0
  %t9006 = extractvalue { i64, i1 } %t9005, 1
  br i1 %t9006, label %szbad9007, label %szok9008
szbad9007:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9008:
  %t9009 = call i64 @"nv.pg_emit"(ptr %a0, i64 8, i64 %t9004, i64 0, i64 0)
  ret void
mnext8980:
  br label %mend8978
mend8978:
  %t9010 = load %"S.RN", ptr %v8770
  %t9014 = extractvalue %"S.RN" %t9010, 0
  %t9015 = icmp eq i32 %t9014, 8
  %t9017 = extractvalue %"S.RN" %t9010, 6
  store %"S.RN" zeroinitializer, ptr %v9018
  %t9019 = select i1 %t9015, ptr %t9017, ptr %v9018
  %t9016 = load %"S.RN", ptr %t9019
  %t9020 = extractvalue %"S.RN" %t9010, 7
  %t9021 = extractvalue %"S.RN" %t9010, 8
  %t9022 = extractvalue %"S.RN" %t9010, 9
  br i1 %t9015, label %mbody9012, label %mnext9013
mbody9012:
  store %"S.RN" %t9016, ptr %v9023
  store i64 %t9020, ptr %v9024
  store i64 %t9021, ptr %v9025
  store i1 %t9022, ptr %v9026
  %t9027 = load i64, ptr %v9024
  store i64 0, ptr %v9028
  store i64 %t9027, ptr %v9029
  br label %chead9030
chead9030:
  %t9034 = load i64, ptr %v9028
  %t9035 = load i64, ptr %v9029
  %t9036 = icmp slt i64 %t9034, %t9035
  br i1 %t9036, label %cbody9031, label %cdone9033
cbody9031:
  %t9037 = load %"S.RN", ptr %v9023
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t9037)
  br label %cstep9032
cstep9032:
  %t9038 = load i64, ptr %v9028
  %t9039 = add i64 %t9038, 1
  store i64 %t9039, ptr %v9028
  br label %chead9030
cdone9033:
  %t9041 = load i64, ptr %v9025
  %t9042 = icmp slt i64 %t9041, 0
  br i1 %t9042, label %then9043, label %else9044
then9043:
  %t9045 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9046 = load i64, ptr %t9045
  store i64 %t9046, ptr %v9047
  %t9048 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9049 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9050 = load i64, ptr %t9049
  %t9052 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9050, i64 1)
  %t9051 = extractvalue { i64, i1 } %t9052, 0
  %t9053 = extractvalue { i64, i1 } %t9052, 1
  br i1 %t9053, label %szbad9054, label %szok9055
szbad9054:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9055:
  store i64 %t9051, ptr %t9048
  %t9056 = call i64 @"nv.pg_emit"(ptr %a0, i64 6, i64 0, i64 0, i64 0)
  store i64 %t9056, ptr %v9057
  %t9058 = load i64, ptr %v9047
  %t9059 = call i64 @"nv.pg_emit"(ptr %a0, i64 9, i64 %t9058, i64 0, i64 0)
  %t9060 = load %"S.RN", ptr %v9023
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t9060)
  %t9061 = load i64, ptr %v9047
  %t9062 = call i64 @"nv.pg_emit"(ptr %a0, i64 10, i64 %t9061, i64 0, i64 0)
  %t9063 = load i64, ptr %v9057
  %t9064 = call i64 @"nv.pg_emit"(ptr %a0, i64 7, i64 %t9063, i64 0, i64 0)
  %t9066 = load i1, ptr %v9026
  br i1 %t9066, label %then9067, label %else9068
then9067:
  %t9069 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9070 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9071 = load i64, ptr %v9057
  %t9072 = getelementptr %List, ptr %t9070, i32 0, i32 0
  %t9073 = load i64, ptr %t9072
  %t9074 = call i64 @__niv_idx(i64 %t9073, i64 %t9071, ptr @.s251)
  %t9075 = getelementptr %List, ptr %t9070, i32 0, i32 2
  %t9076 = load ptr, ptr %t9075
  %t9077 = getelementptr i64, ptr %t9076, i64 %t9074
  %t9078 = load i64, ptr %v9057
  %t9080 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9078, i64 1)
  %t9079 = extractvalue { i64, i1 } %t9080, 0
  %t9081 = extractvalue { i64, i1 } %t9080, 1
  br i1 %t9081, label %szbad9082, label %szok9083
szbad9082:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9083:
  store i64 %t9079, ptr %t9077
  %t9084 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9085 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9086 = load i64, ptr %v9057
  %t9087 = getelementptr %List, ptr %t9085, i32 0, i32 0
  %t9088 = load i64, ptr %t9087
  %t9089 = call i64 @__niv_idx(i64 %t9088, i64 %t9086, ptr @.s252)
  %t9090 = getelementptr %List, ptr %t9085, i32 0, i32 2
  %t9091 = load ptr, ptr %t9090
  %t9092 = getelementptr i64, ptr %t9091, i64 %t9089
  %t9093 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t9094 = load %List, ptr %t9093
  %t9095 = extractvalue %List %t9094, 0
  store i64 %t9095, ptr %t9092
  br label %endif9065
else9068:
  %t9096 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9097 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9098 = load i64, ptr %v9057
  %t9099 = getelementptr %List, ptr %t9097, i32 0, i32 0
  %t9100 = load i64, ptr %t9099
  %t9101 = call i64 @__niv_idx(i64 %t9100, i64 %t9098, ptr @.s251)
  %t9102 = getelementptr %List, ptr %t9097, i32 0, i32 2
  %t9103 = load ptr, ptr %t9102
  %t9104 = getelementptr i64, ptr %t9103, i64 %t9101
  %t9105 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t9106 = load %List, ptr %t9105
  %t9107 = extractvalue %List %t9106, 0
  store i64 %t9107, ptr %t9104
  %t9108 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9109 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9110 = load i64, ptr %v9057
  %t9111 = getelementptr %List, ptr %t9109, i32 0, i32 0
  %t9112 = load i64, ptr %t9111
  %t9113 = call i64 @__niv_idx(i64 %t9112, i64 %t9110, ptr @.s252)
  %t9114 = getelementptr %List, ptr %t9109, i32 0, i32 2
  %t9115 = load ptr, ptr %t9114
  %t9116 = getelementptr i64, ptr %t9115, i64 %t9113
  %t9117 = load i64, ptr %v9057
  %t9119 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9117, i64 1)
  %t9118 = extractvalue { i64, i1 } %t9119, 0
  %t9120 = extractvalue { i64, i1 } %t9119, 1
  br i1 %t9120, label %szbad9121, label %szok9122
szbad9121:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9122:
  store i64 %t9118, ptr %t9116
  br label %endif9065
endif9065:
  ret void
else9044:
  br label %endif9040
endif9040:
  store %List zeroinitializer, ptr %v9123
  %t9124 = load i64, ptr %v9025
  %t9125 = load i64, ptr %v9024
  %t9127 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t9124, i64 %t9125)
  %t9126 = extractvalue { i64, i1 } %t9127, 0
  %t9128 = extractvalue { i64, i1 } %t9127, 1
  br i1 %t9128, label %szbad9129, label %szok9130
szbad9129:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok9130:
  store i64 0, ptr %v9131
  store i64 %t9126, ptr %v9132
  br label %chead9133
chead9133:
  %t9137 = load i64, ptr %v9131
  %t9138 = load i64, ptr %v9132
  %t9139 = icmp slt i64 %t9137, %t9138
  br i1 %t9139, label %cbody9134, label %cdone9136
cbody9134:
  %t9140 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9141 = load i64, ptr %t9140
  store i64 %t9141, ptr %v9047
  %t9142 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9143 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 5
  %t9144 = load i64, ptr %t9143
  %t9146 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9144, i64 1)
  %t9145 = extractvalue { i64, i1 } %t9146, 0
  %t9147 = extractvalue { i64, i1 } %t9146, 1
  br i1 %t9147, label %szbad9148, label %szok9149
szbad9148:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9149:
  store i64 %t9145, ptr %t9142
  %t9150 = call i64 @"nv.pg_emit"(ptr %a0, i64 6, i64 0, i64 0, i64 0)
  store i64 %t9150, ptr %v9057
  %t9151 = load i64, ptr %v9057
  store i64 %t9151, ptr %v9152
  call void @__niv_push(ptr %v9123, ptr %v9152, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9153 = load i64, ptr %v9047
  %t9154 = call i64 @"nv.pg_emit"(ptr %a0, i64 9, i64 %t9153, i64 0, i64 0)
  %t9155 = load %"S.RN", ptr %v9023
  call void @"nv.pg_comp"(ptr %a0, %"S.RN" %t9155)
  %t9156 = load i64, ptr %v9047
  %t9157 = call i64 @"nv.pg_emit"(ptr %a0, i64 10, i64 %t9156, i64 0, i64 0)
  br label %cstep9135
cstep9135:
  %t9158 = load i64, ptr %v9131
  %t9159 = add i64 %t9158, 1
  store i64 %t9159, ptr %v9131
  br label %chead9133
cdone9136:
  %t9160 = load %List, ptr %v9123
  %t9161 = extractvalue %List %t9160, 0
  %t9162 = extractvalue %List %t9160, 2
  store i64 0, ptr %v9163
  br label %fhead9164
fhead9164:
  %t9168 = load i64, ptr %v9163
  %t9169 = icmp slt i64 %t9168, %t9161
  br i1 %t9169, label %fbody9165, label %fdone9167
fbody9165:
  %t9170 = getelementptr i64, ptr %t9162, i64 %t9168
  %t9171 = load i64, ptr %t9170
  store i64 %t9171, ptr %v9172
  %t9174 = load i1, ptr %v9026
  br i1 %t9174, label %then9175, label %else9176
then9175:
  %t9177 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9178 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9179 = load i64, ptr %v9172
  %t9180 = getelementptr %List, ptr %t9178, i32 0, i32 0
  %t9181 = load i64, ptr %t9180
  %t9182 = call i64 @__niv_idx(i64 %t9181, i64 %t9179, ptr @.s251)
  %t9183 = getelementptr %List, ptr %t9178, i32 0, i32 2
  %t9184 = load ptr, ptr %t9183
  %t9185 = getelementptr i64, ptr %t9184, i64 %t9182
  %t9186 = load i64, ptr %v9172
  %t9188 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9186, i64 1)
  %t9187 = extractvalue { i64, i1 } %t9188, 0
  %t9189 = extractvalue { i64, i1 } %t9188, 1
  br i1 %t9189, label %szbad9190, label %szok9191
szbad9190:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9191:
  store i64 %t9187, ptr %t9185
  %t9192 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9193 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9194 = load i64, ptr %v9172
  %t9195 = getelementptr %List, ptr %t9193, i32 0, i32 0
  %t9196 = load i64, ptr %t9195
  %t9197 = call i64 @__niv_idx(i64 %t9196, i64 %t9194, ptr @.s252)
  %t9198 = getelementptr %List, ptr %t9193, i32 0, i32 2
  %t9199 = load ptr, ptr %t9198
  %t9200 = getelementptr i64, ptr %t9199, i64 %t9197
  %t9201 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t9202 = load %List, ptr %t9201
  %t9203 = extractvalue %List %t9202, 0
  store i64 %t9203, ptr %t9200
  br label %endif9173
else9176:
  %t9204 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9205 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 1
  %t9206 = load i64, ptr %v9172
  %t9207 = getelementptr %List, ptr %t9205, i32 0, i32 0
  %t9208 = load i64, ptr %t9207
  %t9209 = call i64 @__niv_idx(i64 %t9208, i64 %t9206, ptr @.s251)
  %t9210 = getelementptr %List, ptr %t9205, i32 0, i32 2
  %t9211 = load ptr, ptr %t9210
  %t9212 = getelementptr i64, ptr %t9211, i64 %t9209
  %t9213 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 0
  %t9214 = load %List, ptr %t9213
  %t9215 = extractvalue %List %t9214, 0
  store i64 %t9215, ptr %t9212
  %t9216 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9217 = getelementptr %"S.Prog", ptr %a0, i32 0, i32 2
  %t9218 = load i64, ptr %v9172
  %t9219 = getelementptr %List, ptr %t9217, i32 0, i32 0
  %t9220 = load i64, ptr %t9219
  %t9221 = call i64 @__niv_idx(i64 %t9220, i64 %t9218, ptr @.s252)
  %t9222 = getelementptr %List, ptr %t9217, i32 0, i32 2
  %t9223 = load ptr, ptr %t9222
  %t9224 = getelementptr i64, ptr %t9223, i64 %t9221
  %t9225 = load i64, ptr %v9172
  %t9227 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9225, i64 1)
  %t9226 = extractvalue { i64, i1 } %t9227, 0
  %t9228 = extractvalue { i64, i1 } %t9227, 1
  br i1 %t9228, label %szbad9229, label %szok9230
szbad9229:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9230:
  store i64 %t9226, ptr %t9224
  br label %endif9173
endif9173:
  br label %fstep9166
fstep9166:
  %t9231 = load i64, ptr %v9163
  %t9232 = add i64 %t9231, 1
  store i64 %t9232, ptr %v9163
  br label %fhead9164
fdone9167:
  br label %mend9011
mnext9013:
  br label %mend9011
mend9011:
  ret void
}
define %"S.Prog" @"nv.re_new"(ptr %a0, ptr %a1) {
entry:
  %v9233 = alloca ptr
  %v9234 = alloca ptr
  %v9235 = alloca %List
  %v9237 = alloca %List
  %v9241 = alloca i64
  %v9250 = alloca i32
  %v9253 = alloca i64
  %v9262 = alloca %"S.RP"
  %v9264 = alloca %"S.RN"
  %v9270 = alloca i1
  %v9299 = alloca %List
  %v9300 = alloca %List
  %v9301 = alloca %List
  %v9302 = alloca %List
  %v9303 = alloca %List
  %v9323 = alloca %"S.Prog"
  store ptr %a0, ptr %v9233
  store ptr %a1, ptr %v9234
  br label %start
start:
  store %List zeroinitializer, ptr %v9235
  %t9236 = load ptr, ptr %v9234
  call void @nv_chars(ptr %v9237, ptr %t9236)
  %t9238 = load %List, ptr %v9237
  %t9239 = extractvalue %List %t9238, 0
  %t9240 = extractvalue %List %t9238, 2
  store i64 0, ptr %v9241
  br label %fhead9242
fhead9242:
  %t9246 = load i64, ptr %v9241
  %t9247 = icmp slt i64 %t9246, %t9239
  br i1 %t9247, label %fbody9243, label %fdone9245
fbody9243:
  %t9248 = getelementptr i32, ptr %t9240, i64 %t9246
  %t9249 = load i32, ptr %t9248
  store i32 %t9249, ptr %v9250
  %t9251 = load i32, ptr %v9250
  %t9252 = zext i32 %t9251 to i64
  store i64 %t9252, ptr %v9253
  call void @__niv_push(ptr %v9235, ptr %v9253, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %fstep9244
fstep9244:
  %t9254 = load i64, ptr %v9241
  %t9255 = add i64 %t9254, 1
  store i64 %t9255, ptr %v9241
  br label %fhead9242
fdone9245:
  %t9256 = load %List, ptr %v9235
  %t9257 = call %List @"clone.List_of_Int"(%List %t9256)
  %t9258 = insertvalue %"S.RP" undef, %List %t9257, 0
  %t9259 = insertvalue %"S.RP" %t9258, i64 0, 1
  %t9260 = insertvalue %"S.RP" %t9259, i64 0, 2
  %t9261 = insertvalue %"S.RP" %t9260, ptr @.s2, 3
  store %"S.RP" %t9261, ptr %v9262
  %t9263 = call %"S.RN" @"nv.rp_alt"(ptr %v9262)
  store %"S.RN" %t9263, ptr %v9264
  %t9266 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 3
  %t9267 = load ptr, ptr %t9266
  %t9269 = call i32 @strcmp(ptr %t9267, ptr @.s2)
  %t9268 = icmp eq i32 %t9269, 0
  store i1 %t9268, ptr %v9270
  br i1 %t9268, label %rhs9271, label %done9272
rhs9271:
  %t9273 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 1
  %t9274 = load i64, ptr %t9273
  %t9275 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 0
  %t9276 = load %List, ptr %t9275
  %t9277 = extractvalue %List %t9276, 0
  %t9278 = icmp slt i64 %t9274, %t9277
  store i1 %t9278, ptr %v9270
  br label %done9272
done9272:
  %t9279 = load i1, ptr %v9270
  br i1 %t9279, label %then9280, label %else9281
then9280:
  call void @"nv.rp_fail"(ptr %v9262, ptr @.s253)
  br label %endif9265
else9281:
  br label %endif9265
endif9265:
  %t9283 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 3
  %t9284 = load ptr, ptr %t9283
  %t9286 = call i32 @strcmp(ptr %t9284, ptr @.s2)
  %t9285 = icmp ne i32 %t9286, 0
  br i1 %t9285, label %then9287, label %else9288
then9287:
  %t9289 = load ptr, ptr %v9233
  %t9290 = call ptr @__niv_cat(ptr %t9289, ptr @.s254)
  %t9291 = load ptr, ptr %v9234
  %t9292 = call ptr @__niv_cat(ptr %t9290, ptr %t9291)
  %t9293 = call ptr @__niv_cat(ptr %t9292, ptr @.s255)
  %t9294 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 3
  %t9295 = load ptr, ptr %t9294
  %t9296 = call ptr @__niv_cat(ptr %t9293, ptr %t9295)
  %t9298 = call ptr @__niv_cat(ptr %t9296, ptr @.s2)
  call void @__niv_crash(ptr %t9298)
  unreachable
else9288:
  br label %endif9282
endif9282:
  store %List zeroinitializer, ptr %v9299
  store %List zeroinitializer, ptr %v9300
  store %List zeroinitializer, ptr %v9301
  store %List zeroinitializer, ptr %v9302
  store %List zeroinitializer, ptr %v9303
  %t9304 = load %List, ptr %v9299
  %t9305 = call %List @"clone.List_of_Int"(%List %t9304)
  %t9306 = insertvalue %"S.Prog" undef, %List %t9305, 0
  %t9307 = load %List, ptr %v9300
  %t9308 = call %List @"clone.List_of_Int"(%List %t9307)
  %t9309 = insertvalue %"S.Prog" %t9306, %List %t9308, 1
  %t9310 = load %List, ptr %v9301
  %t9311 = call %List @"clone.List_of_Int"(%List %t9310)
  %t9312 = insertvalue %"S.Prog" %t9309, %List %t9311, 2
  %t9313 = load %List, ptr %v9302
  %t9314 = call %List @"clone.List_of_Int"(%List %t9313)
  %t9315 = insertvalue %"S.Prog" %t9312, %List %t9314, 3
  %t9316 = load %List, ptr %v9303
  %t9317 = call %List @"clone.List_of_Int"(%List %t9316)
  %t9318 = insertvalue %"S.Prog" %t9315, %List %t9317, 4
  %t9319 = insertvalue %"S.Prog" %t9318, i64 0, 5
  %t9320 = getelementptr %"S.RP", ptr %v9262, i32 0, i32 2
  %t9321 = load i64, ptr %t9320
  %t9322 = insertvalue %"S.Prog" %t9319, i64 %t9321, 6
  store %"S.Prog" %t9322, ptr %v9323
  %t9324 = load %"S.RN", ptr %v9264
  call void @"nv.pg_comp"(ptr %v9323, %"S.RN" %t9324)
  %t9325 = call i64 @"nv.pg_emit"(ptr %v9323, i64 11, i64 0, i64 0, i64 0)
  %t9326 = load %"S.Prog", ptr %v9323
  %t9342 = call %"S.Prog" @"clone.Prog"(%"S.Prog" %t9326)
  ret %"S.Prog" %t9342
}
define i1 @"nv.re_isw"(i64 %a0) {
entry:
  %v9343 = alloca i64
  %v9346 = alloca i1
  %v9352 = alloca i1
  %v9357 = alloca i1
  %v9364 = alloca i1
  %v9369 = alloca i1
  %v9376 = alloca i1
  store i64 %a0, ptr %v9343
  br label %start
start:
  %t9344 = load i64, ptr %v9343
  %t9345 = icmp sge i64 %t9344, 48
  store i1 %t9345, ptr %v9346
  br i1 %t9345, label %rhs9347, label %done9348
rhs9347:
  %t9349 = load i64, ptr %v9343
  %t9350 = icmp sle i64 %t9349, 57
  store i1 %t9350, ptr %v9346
  br label %done9348
done9348:
  %t9351 = load i1, ptr %v9346
  store i1 %t9351, ptr %v9352
  br i1 %t9351, label %done9354, label %rhs9353
rhs9353:
  %t9355 = load i64, ptr %v9343
  %t9356 = icmp sge i64 %t9355, 65
  store i1 %t9356, ptr %v9357
  br i1 %t9356, label %rhs9358, label %done9359
rhs9358:
  %t9360 = load i64, ptr %v9343
  %t9361 = icmp sle i64 %t9360, 90
  store i1 %t9361, ptr %v9357
  br label %done9359
done9359:
  %t9362 = load i1, ptr %v9357
  store i1 %t9362, ptr %v9352
  br label %done9354
done9354:
  %t9363 = load i1, ptr %v9352
  store i1 %t9363, ptr %v9364
  br i1 %t9363, label %done9366, label %rhs9365
rhs9365:
  %t9367 = load i64, ptr %v9343
  %t9368 = icmp sge i64 %t9367, 97
  store i1 %t9368, ptr %v9369
  br i1 %t9368, label %rhs9370, label %done9371
rhs9370:
  %t9372 = load i64, ptr %v9343
  %t9373 = icmp sle i64 %t9372, 122
  store i1 %t9373, ptr %v9369
  br label %done9371
done9371:
  %t9374 = load i1, ptr %v9369
  store i1 %t9374, ptr %v9364
  br label %done9366
done9366:
  %t9375 = load i1, ptr %v9364
  store i1 %t9375, ptr %v9376
  br i1 %t9375, label %done9378, label %rhs9377
rhs9377:
  %t9379 = load i64, ptr %v9343
  %t9380 = icmp eq i64 %t9379, 95
  store i1 %t9380, ptr %v9376
  br label %done9378
done9378:
  %t9381 = load i1, ptr %v9376
  ret i1 %t9381
}
define %List @"nv.re_run"(%"S.Prog" %a0, %List %a1, i64 %a2) {
entry:
  %v9382 = alloca %"S.Prog"
  %v9383 = alloca %List
  %v9384 = alloca i64
  %v9404 = alloca i64
  %v9405 = alloca %List
  %v9407 = alloca i64
  %v9408 = alloca i64
  %v9417 = alloca i64
  %v9420 = alloca %List
  %v9423 = alloca i64
  %v9424 = alloca i64
  %v9426 = alloca i64
  %v9439 = alloca i64
  %v9452 = alloca i64
  %v9453 = alloca i1
  %v9484 = alloca i1
  %v9529 = alloca i1
  %v9561 = alloca i1
  %v9576 = alloca i64
  %v9586 = alloca i64
  %v9587 = alloca i64
  %v9626 = alloca i1
  %v9679 = alloca i1
  %v9684 = alloca i1
  %v9745 = alloca i1
  %v9763 = alloca i1
  %v9767 = alloca i1
  %v9780 = alloca i1
  %v9798 = alloca i64
  %v9808 = alloca i64
  %v9810 = alloca i64
  %v9839 = alloca i64
  %v9849 = alloca i64
  %v9866 = alloca i64
  %v9894 = alloca i64
  %v9910 = alloca i64
  %v9933 = alloca i64
  %v10004 = alloca i1
  %v10011 = alloca i1
  %v10019 = alloca i64
  %v10033 = alloca i64
  %v10047 = alloca i64
  %v10061 = alloca i64
  %v10088 = alloca %List
  %v10091 = alloca %List
  store %"S.Prog" %a0, ptr %v9382
  store %List %a1, ptr %v9383
  store i64 %a2, ptr %v9384
  br label %start
start:
  %t9385 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 6
  %t9386 = load i64, ptr %t9385
  %t9388 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9386, i64 1)
  %t9387 = extractvalue { i64, i1 } %t9388, 0
  %t9389 = extractvalue { i64, i1 } %t9388, 1
  br i1 %t9389, label %szbad9390, label %szok9391
szbad9390:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9391:
  %t9393 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t9387)
  %t9392 = extractvalue { i64, i1 } %t9393, 0
  %t9394 = extractvalue { i64, i1 } %t9393, 1
  br i1 %t9394, label %szbad9395, label %szok9396
szbad9395:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok9396:
  %t9397 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 5
  %t9398 = load i64, ptr %t9397
  %t9400 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9392, i64 %t9398)
  %t9399 = extractvalue { i64, i1 } %t9400, 0
  %t9401 = extractvalue { i64, i1 } %t9400, 1
  br i1 %t9401, label %szbad9402, label %szok9403
szbad9402:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9403:
  store i64 %t9399, ptr %v9404
  store %List zeroinitializer, ptr %v9405
  %t9406 = load i64, ptr %v9404
  store i64 0, ptr %v9407
  store i64 %t9406, ptr %v9408
  br label %chead9409
chead9409:
  %t9413 = load i64, ptr %v9407
  %t9414 = load i64, ptr %v9408
  %t9415 = icmp slt i64 %t9413, %t9414
  br i1 %t9415, label %cbody9410, label %cdone9412
cbody9410:
  %t9416 = sub i64 0, 1
  store i64 %t9416, ptr %v9417
  call void @__niv_push(ptr %v9405, ptr %v9417, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %cstep9411
cstep9411:
  %t9418 = load i64, ptr %v9407
  %t9419 = add i64 %t9418, 1
  store i64 %t9419, ptr %v9407
  br label %chead9409
cdone9412:
  store %List zeroinitializer, ptr %v9420
  %t9421 = load %List, ptr %v9383
  %t9422 = extractvalue %List %t9421, 0
  store i64 %t9422, ptr %v9423
  store i64 0, ptr %v9424
  %t9425 = load i64, ptr %v9384
  store i64 %t9425, ptr %v9426
  %t9427 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 6
  %t9428 = load i64, ptr %t9427
  %t9430 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9428, i64 1)
  %t9429 = extractvalue { i64, i1 } %t9430, 0
  %t9431 = extractvalue { i64, i1 } %t9430, 1
  br i1 %t9431, label %szbad9432, label %szok9433
szbad9432:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9433:
  %t9435 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t9429)
  %t9434 = extractvalue { i64, i1 } %t9435, 0
  %t9436 = extractvalue { i64, i1 } %t9435, 1
  br i1 %t9436, label %szbad9437, label %szok9438
szbad9437:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok9438:
  store i64 %t9434, ptr %v9439
  br label %head9440
head9440:
  br i1 true, label %body9441, label %done9442
body9441:
  %t9443 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 0
  %t9444 = load i64, ptr %v9424
  %t9445 = getelementptr %List, ptr %t9443, i32 0, i32 0
  %t9446 = load i64, ptr %t9445
  %t9447 = call i64 @__niv_idx(i64 %t9446, i64 %t9444, ptr @.s257)
  %t9448 = getelementptr %List, ptr %t9443, i32 0, i32 2
  %t9449 = load ptr, ptr %t9448
  %t9450 = getelementptr i64, ptr %t9449, i64 %t9447
  %t9451 = load i64, ptr %t9450
  store i64 %t9451, ptr %v9452
  store i1 false, ptr %v9453
  %t9455 = load i64, ptr %v9452
  %t9456 = icmp eq i64 %t9455, 11
  br i1 %t9456, label %then9457, label %else9458
then9457:
  %t9459 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9460 = load i64, ptr %t9459
  %t9461 = call i64 @__niv_idx(i64 %t9460, i64 0, ptr @.s258)
  %t9462 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9463 = load ptr, ptr %t9462
  %t9464 = getelementptr i64, ptr %t9463, i64 %t9461
  %t9465 = load i64, ptr %v9384
  store i64 %t9465, ptr %t9464
  %t9466 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9467 = load i64, ptr %t9466
  %t9468 = call i64 @__niv_idx(i64 %t9467, i64 1, ptr @.s258)
  %t9469 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9470 = load ptr, ptr %t9469
  %t9471 = getelementptr i64, ptr %t9470, i64 %t9468
  %t9472 = load i64, ptr %v9426
  store i64 %t9472, ptr %t9471
  %t9473 = load %List, ptr %v9405
  %t9474 = call %List @"clone.List_of_Int"(%List %t9473)
  ret %List %t9474
else9458:
  br label %endif9454
endif9454:
  %t9476 = load i64, ptr %v9452
  %t9477 = icmp eq i64 %t9476, 0
  br i1 %t9477, label %then9478, label %else9479
then9478:
  %t9481 = load i64, ptr %v9426
  %t9482 = load i64, ptr %v9423
  %t9483 = icmp slt i64 %t9481, %t9482
  store i1 %t9483, ptr %v9484
  br i1 %t9483, label %rhs9485, label %done9486
rhs9485:
  %t9487 = load i64, ptr %v9426
  %t9488 = getelementptr %List, ptr %v9383, i32 0, i32 0
  %t9489 = load i64, ptr %t9488
  %t9490 = call i64 @__niv_idx(i64 %t9489, i64 %t9487, ptr @.s259)
  %t9491 = getelementptr %List, ptr %v9383, i32 0, i32 2
  %t9492 = load ptr, ptr %t9491
  %t9493 = getelementptr i64, ptr %t9492, i64 %t9490
  %t9494 = load i64, ptr %t9493
  %t9495 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9496 = load i64, ptr %v9424
  %t9497 = getelementptr %List, ptr %t9495, i32 0, i32 0
  %t9498 = load i64, ptr %t9497
  %t9499 = call i64 @__niv_idx(i64 %t9498, i64 %t9496, ptr @.s251)
  %t9500 = getelementptr %List, ptr %t9495, i32 0, i32 2
  %t9501 = load ptr, ptr %t9500
  %t9502 = getelementptr i64, ptr %t9501, i64 %t9499
  %t9503 = load i64, ptr %t9502
  %t9504 = icmp eq i64 %t9494, %t9503
  store i1 %t9504, ptr %v9484
  br label %done9486
done9486:
  %t9505 = load i1, ptr %v9484
  br i1 %t9505, label %then9506, label %else9507
then9506:
  %t9508 = load i64, ptr %v9424
  %t9510 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9508, i64 1)
  %t9509 = extractvalue { i64, i1 } %t9510, 0
  %t9511 = extractvalue { i64, i1 } %t9510, 1
  br i1 %t9511, label %szbad9512, label %szok9513
szbad9512:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9513:
  store i64 %t9509, ptr %v9424
  %t9514 = load i64, ptr %v9426
  %t9516 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9514, i64 1)
  %t9515 = extractvalue { i64, i1 } %t9516, 0
  %t9517 = extractvalue { i64, i1 } %t9516, 1
  br i1 %t9517, label %szbad9518, label %szok9519
szbad9518:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9519:
  store i64 %t9515, ptr %v9426
  br label %endif9480
else9507:
  store i1 true, ptr %v9453
  br label %endif9480
endif9480:
  br label %endif9475
else9479:
  br label %endif9475
endif9475:
  %t9521 = load i64, ptr %v9452
  %t9522 = icmp eq i64 %t9521, 1
  br i1 %t9522, label %then9523, label %else9524
then9523:
  %t9526 = load i64, ptr %v9426
  %t9527 = load i64, ptr %v9423
  %t9528 = icmp slt i64 %t9526, %t9527
  store i1 %t9528, ptr %v9529
  br i1 %t9528, label %rhs9530, label %done9531
rhs9530:
  %t9532 = load i64, ptr %v9426
  %t9533 = getelementptr %List, ptr %v9383, i32 0, i32 0
  %t9534 = load i64, ptr %t9533
  %t9535 = call i64 @__niv_idx(i64 %t9534, i64 %t9532, ptr @.s259)
  %t9536 = getelementptr %List, ptr %v9383, i32 0, i32 2
  %t9537 = load ptr, ptr %t9536
  %t9538 = getelementptr i64, ptr %t9537, i64 %t9535
  %t9539 = load i64, ptr %t9538
  %t9540 = icmp ne i64 %t9539, 10
  store i1 %t9540, ptr %v9529
  br label %done9531
done9531:
  %t9541 = load i1, ptr %v9529
  br i1 %t9541, label %then9542, label %else9543
then9542:
  %t9544 = load i64, ptr %v9424
  %t9546 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9544, i64 1)
  %t9545 = extractvalue { i64, i1 } %t9546, 0
  %t9547 = extractvalue { i64, i1 } %t9546, 1
  br i1 %t9547, label %szbad9548, label %szok9549
szbad9548:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9549:
  store i64 %t9545, ptr %v9424
  %t9550 = load i64, ptr %v9426
  %t9552 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9550, i64 1)
  %t9551 = extractvalue { i64, i1 } %t9552, 0
  %t9553 = extractvalue { i64, i1 } %t9552, 1
  br i1 %t9553, label %szbad9554, label %szok9555
szbad9554:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9555:
  store i64 %t9551, ptr %v9426
  br label %endif9525
else9543:
  store i1 true, ptr %v9453
  br label %endif9525
endif9525:
  br label %endif9520
else9524:
  br label %endif9520
endif9520:
  %t9557 = load i64, ptr %v9452
  %t9558 = icmp eq i64 %t9557, 2
  br i1 %t9558, label %then9559, label %else9560
then9559:
  store i1 false, ptr %v9561
  %t9563 = load i64, ptr %v9426
  %t9564 = load i64, ptr %v9423
  %t9565 = icmp slt i64 %t9563, %t9564
  br i1 %t9565, label %then9566, label %else9567
then9566:
  %t9568 = load i64, ptr %v9426
  %t9569 = getelementptr %List, ptr %v9383, i32 0, i32 0
  %t9570 = load i64, ptr %t9569
  %t9571 = call i64 @__niv_idx(i64 %t9570, i64 %t9568, ptr @.s259)
  %t9572 = getelementptr %List, ptr %v9383, i32 0, i32 2
  %t9573 = load ptr, ptr %t9572
  %t9574 = getelementptr i64, ptr %t9573, i64 %t9571
  %t9575 = load i64, ptr %t9574
  store i64 %t9575, ptr %v9576
  %t9577 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 2
  %t9578 = load i64, ptr %v9424
  %t9579 = getelementptr %List, ptr %t9577, i32 0, i32 0
  %t9580 = load i64, ptr %t9579
  %t9581 = call i64 @__niv_idx(i64 %t9580, i64 %t9578, ptr @.s252)
  %t9582 = getelementptr %List, ptr %t9577, i32 0, i32 2
  %t9583 = load ptr, ptr %t9582
  %t9584 = getelementptr i64, ptr %t9583, i64 %t9581
  %t9585 = load i64, ptr %t9584
  store i64 0, ptr %v9586
  store i64 %t9585, ptr %v9587
  br label %chead9588
chead9588:
  %t9592 = load i64, ptr %v9586
  %t9593 = load i64, ptr %v9587
  %t9594 = icmp slt i64 %t9592, %t9593
  br i1 %t9594, label %cbody9589, label %cdone9591
cbody9589:
  %t9596 = load i64, ptr %v9576
  %t9597 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 4
  %t9598 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9599 = load i64, ptr %v9424
  %t9600 = getelementptr %List, ptr %t9598, i32 0, i32 0
  %t9601 = load i64, ptr %t9600
  %t9602 = call i64 @__niv_idx(i64 %t9601, i64 %t9599, ptr @.s251)
  %t9603 = getelementptr %List, ptr %t9598, i32 0, i32 2
  %t9604 = load ptr, ptr %t9603
  %t9605 = getelementptr i64, ptr %t9604, i64 %t9602
  %t9606 = load i64, ptr %t9605
  %t9607 = load i64, ptr %v9586
  %t9609 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t9607)
  %t9608 = extractvalue { i64, i1 } %t9609, 0
  %t9610 = extractvalue { i64, i1 } %t9609, 1
  br i1 %t9610, label %szbad9611, label %szok9612
szbad9611:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok9612:
  %t9614 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9606, i64 %t9608)
  %t9613 = extractvalue { i64, i1 } %t9614, 0
  %t9615 = extractvalue { i64, i1 } %t9614, 1
  br i1 %t9615, label %szbad9616, label %szok9617
szbad9616:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9617:
  %t9618 = getelementptr %List, ptr %t9597, i32 0, i32 0
  %t9619 = load i64, ptr %t9618
  %t9620 = call i64 @__niv_idx(i64 %t9619, i64 %t9613, ptr @.s260)
  %t9621 = getelementptr %List, ptr %t9597, i32 0, i32 2
  %t9622 = load ptr, ptr %t9621
  %t9623 = getelementptr i64, ptr %t9622, i64 %t9620
  %t9624 = load i64, ptr %t9623
  %t9625 = icmp sge i64 %t9596, %t9624
  store i1 %t9625, ptr %v9626
  br i1 %t9625, label %rhs9627, label %done9628
rhs9627:
  %t9629 = load i64, ptr %v9576
  %t9630 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 4
  %t9631 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9632 = load i64, ptr %v9424
  %t9633 = getelementptr %List, ptr %t9631, i32 0, i32 0
  %t9634 = load i64, ptr %t9633
  %t9635 = call i64 @__niv_idx(i64 %t9634, i64 %t9632, ptr @.s251)
  %t9636 = getelementptr %List, ptr %t9631, i32 0, i32 2
  %t9637 = load ptr, ptr %t9636
  %t9638 = getelementptr i64, ptr %t9637, i64 %t9635
  %t9639 = load i64, ptr %t9638
  %t9640 = load i64, ptr %v9586
  %t9642 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t9640)
  %t9641 = extractvalue { i64, i1 } %t9642, 0
  %t9643 = extractvalue { i64, i1 } %t9642, 1
  br i1 %t9643, label %szbad9644, label %szok9645
szbad9644:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok9645:
  %t9647 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9639, i64 %t9641)
  %t9646 = extractvalue { i64, i1 } %t9647, 0
  %t9648 = extractvalue { i64, i1 } %t9647, 1
  br i1 %t9648, label %szbad9649, label %szok9650
szbad9649:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9650:
  %t9652 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9646, i64 1)
  %t9651 = extractvalue { i64, i1 } %t9652, 0
  %t9653 = extractvalue { i64, i1 } %t9652, 1
  br i1 %t9653, label %szbad9654, label %szok9655
szbad9654:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9655:
  %t9656 = getelementptr %List, ptr %t9630, i32 0, i32 0
  %t9657 = load i64, ptr %t9656
  %t9658 = call i64 @__niv_idx(i64 %t9657, i64 %t9651, ptr @.s260)
  %t9659 = getelementptr %List, ptr %t9630, i32 0, i32 2
  %t9660 = load ptr, ptr %t9659
  %t9661 = getelementptr i64, ptr %t9660, i64 %t9658
  %t9662 = load i64, ptr %t9661
  %t9663 = icmp sle i64 %t9629, %t9662
  store i1 %t9663, ptr %v9626
  br label %done9628
done9628:
  %t9664 = load i1, ptr %v9626
  br i1 %t9664, label %then9665, label %else9666
then9665:
  store i1 true, ptr %v9561
  br label %endif9595
else9666:
  br label %endif9595
endif9595:
  br label %cstep9590
cstep9590:
  %t9667 = load i64, ptr %v9586
  %t9668 = add i64 %t9667, 1
  store i64 %t9668, ptr %v9586
  br label %chead9588
cdone9591:
  br label %endif9562
else9567:
  br label %endif9562
endif9562:
  %t9669 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 3
  %t9670 = load i64, ptr %v9424
  %t9671 = getelementptr %List, ptr %t9669, i32 0, i32 0
  %t9672 = load i64, ptr %t9671
  %t9673 = call i64 @__niv_idx(i64 %t9672, i64 %t9670, ptr @.s261)
  %t9674 = getelementptr %List, ptr %t9669, i32 0, i32 2
  %t9675 = load ptr, ptr %t9674
  %t9676 = getelementptr i64, ptr %t9675, i64 %t9673
  %t9677 = load i64, ptr %t9676
  %t9678 = icmp eq i64 %t9677, 0
  store i1 %t9678, ptr %v9679
  %t9681 = load i64, ptr %v9426
  %t9682 = load i64, ptr %v9423
  %t9683 = icmp slt i64 %t9681, %t9682
  store i1 %t9683, ptr %v9684
  br i1 %t9683, label %rhs9685, label %done9686
rhs9685:
  %t9687 = load i1, ptr %v9561
  %t9688 = load i1, ptr %v9679
  %t9689 = icmp eq i1 %t9687, %t9688
  store i1 %t9689, ptr %v9684
  br label %done9686
done9686:
  %t9690 = load i1, ptr %v9684
  br i1 %t9690, label %then9691, label %else9692
then9691:
  %t9693 = load i64, ptr %v9424
  %t9695 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9693, i64 1)
  %t9694 = extractvalue { i64, i1 } %t9695, 0
  %t9696 = extractvalue { i64, i1 } %t9695, 1
  br i1 %t9696, label %szbad9697, label %szok9698
szbad9697:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9698:
  store i64 %t9694, ptr %v9424
  %t9699 = load i64, ptr %v9426
  %t9701 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9699, i64 1)
  %t9700 = extractvalue { i64, i1 } %t9701, 0
  %t9702 = extractvalue { i64, i1 } %t9701, 1
  br i1 %t9702, label %szbad9703, label %szok9704
szbad9703:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9704:
  store i64 %t9700, ptr %v9426
  br label %endif9680
else9692:
  store i1 true, ptr %v9453
  br label %endif9680
endif9680:
  br label %endif9556
else9560:
  br label %endif9556
endif9556:
  %t9706 = load i64, ptr %v9452
  %t9707 = icmp eq i64 %t9706, 3
  br i1 %t9707, label %then9708, label %else9709
then9708:
  %t9711 = load i64, ptr %v9426
  %t9712 = icmp eq i64 %t9711, 0
  br i1 %t9712, label %then9713, label %else9714
then9713:
  %t9715 = load i64, ptr %v9424
  %t9717 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9715, i64 1)
  %t9716 = extractvalue { i64, i1 } %t9717, 0
  %t9718 = extractvalue { i64, i1 } %t9717, 1
  br i1 %t9718, label %szbad9719, label %szok9720
szbad9719:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9720:
  store i64 %t9716, ptr %v9424
  br label %endif9710
else9714:
  store i1 true, ptr %v9453
  br label %endif9710
endif9710:
  br label %endif9705
else9709:
  br label %endif9705
endif9705:
  %t9722 = load i64, ptr %v9452
  %t9723 = icmp eq i64 %t9722, 4
  br i1 %t9723, label %then9724, label %else9725
then9724:
  %t9727 = load i64, ptr %v9426
  %t9728 = load i64, ptr %v9423
  %t9729 = icmp eq i64 %t9727, %t9728
  br i1 %t9729, label %then9730, label %else9731
then9730:
  %t9732 = load i64, ptr %v9424
  %t9734 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9732, i64 1)
  %t9733 = extractvalue { i64, i1 } %t9734, 0
  %t9735 = extractvalue { i64, i1 } %t9734, 1
  br i1 %t9735, label %szbad9736, label %szok9737
szbad9736:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9737:
  store i64 %t9733, ptr %v9424
  br label %endif9726
else9731:
  store i1 true, ptr %v9453
  br label %endif9726
endif9726:
  br label %endif9721
else9725:
  br label %endif9721
endif9721:
  %t9739 = load i64, ptr %v9452
  %t9740 = icmp eq i64 %t9739, 5
  br i1 %t9740, label %then9741, label %else9742
then9741:
  %t9743 = load i64, ptr %v9426
  %t9744 = icmp sgt i64 %t9743, 0
  store i1 %t9744, ptr %v9745
  br i1 %t9744, label %rhs9746, label %done9747
rhs9746:
  %t9748 = load i64, ptr %v9426
  %t9750 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t9748, i64 1)
  %t9749 = extractvalue { i64, i1 } %t9750, 0
  %t9751 = extractvalue { i64, i1 } %t9750, 1
  br i1 %t9751, label %szbad9752, label %szok9753
szbad9752:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok9753:
  %t9754 = getelementptr %List, ptr %v9383, i32 0, i32 0
  %t9755 = load i64, ptr %t9754
  %t9756 = call i64 @__niv_idx(i64 %t9755, i64 %t9749, ptr @.s259)
  %t9757 = getelementptr %List, ptr %v9383, i32 0, i32 2
  %t9758 = load ptr, ptr %t9757
  %t9759 = getelementptr i64, ptr %t9758, i64 %t9756
  %t9760 = load i64, ptr %t9759
  %t9761 = call i1 @"nv.re_isw"(i64 %t9760)
  store i1 %t9761, ptr %v9745
  br label %done9747
done9747:
  %t9762 = load i1, ptr %v9745
  store i1 %t9762, ptr %v9763
  %t9764 = load i64, ptr %v9426
  %t9765 = load i64, ptr %v9423
  %t9766 = icmp slt i64 %t9764, %t9765
  store i1 %t9766, ptr %v9767
  br i1 %t9766, label %rhs9768, label %done9769
rhs9768:
  %t9770 = load i64, ptr %v9426
  %t9771 = getelementptr %List, ptr %v9383, i32 0, i32 0
  %t9772 = load i64, ptr %t9771
  %t9773 = call i64 @__niv_idx(i64 %t9772, i64 %t9770, ptr @.s259)
  %t9774 = getelementptr %List, ptr %v9383, i32 0, i32 2
  %t9775 = load ptr, ptr %t9774
  %t9776 = getelementptr i64, ptr %t9775, i64 %t9773
  %t9777 = load i64, ptr %t9776
  %t9778 = call i1 @"nv.re_isw"(i64 %t9777)
  store i1 %t9778, ptr %v9767
  br label %done9769
done9769:
  %t9779 = load i1, ptr %v9767
  store i1 %t9779, ptr %v9780
  %t9782 = load i1, ptr %v9763
  %t9783 = load i1, ptr %v9780
  %t9784 = icmp ne i1 %t9782, %t9783
  br i1 %t9784, label %then9785, label %else9786
then9785:
  %t9787 = load i64, ptr %v9424
  %t9789 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9787, i64 1)
  %t9788 = extractvalue { i64, i1 } %t9789, 0
  %t9790 = extractvalue { i64, i1 } %t9789, 1
  br i1 %t9790, label %szbad9791, label %szok9792
szbad9791:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9792:
  store i64 %t9788, ptr %v9424
  br label %endif9781
else9786:
  store i1 true, ptr %v9453
  br label %endif9781
endif9781:
  br label %endif9738
else9742:
  br label %endif9738
endif9738:
  %t9794 = load i64, ptr %v9452
  %t9795 = icmp eq i64 %t9794, 6
  br i1 %t9795, label %then9796, label %else9797
then9796:
  store i64 0, ptr %v9798
  call void @__niv_push(ptr %v9420, ptr %v9798, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9799 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 2
  %t9800 = load i64, ptr %v9424
  %t9801 = getelementptr %List, ptr %t9799, i32 0, i32 0
  %t9802 = load i64, ptr %t9801
  %t9803 = call i64 @__niv_idx(i64 %t9802, i64 %t9800, ptr @.s252)
  %t9804 = getelementptr %List, ptr %t9799, i32 0, i32 2
  %t9805 = load ptr, ptr %t9804
  %t9806 = getelementptr i64, ptr %t9805, i64 %t9803
  %t9807 = load i64, ptr %t9806
  store i64 %t9807, ptr %v9808
  call void @__niv_push(ptr %v9420, ptr %v9808, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9809 = load i64, ptr %v9426
  store i64 %t9809, ptr %v9810
  call void @__niv_push(ptr %v9420, ptr %v9810, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9811 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9812 = load i64, ptr %v9424
  %t9813 = getelementptr %List, ptr %t9811, i32 0, i32 0
  %t9814 = load i64, ptr %t9813
  %t9815 = call i64 @__niv_idx(i64 %t9814, i64 %t9812, ptr @.s251)
  %t9816 = getelementptr %List, ptr %t9811, i32 0, i32 2
  %t9817 = load ptr, ptr %t9816
  %t9818 = getelementptr i64, ptr %t9817, i64 %t9815
  %t9819 = load i64, ptr %t9818
  store i64 %t9819, ptr %v9424
  br label %endif9793
else9797:
  br label %endif9793
endif9793:
  %t9821 = load i64, ptr %v9452
  %t9822 = icmp eq i64 %t9821, 7
  br i1 %t9822, label %then9823, label %else9824
then9823:
  %t9825 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9826 = load i64, ptr %v9424
  %t9827 = getelementptr %List, ptr %t9825, i32 0, i32 0
  %t9828 = load i64, ptr %t9827
  %t9829 = call i64 @__niv_idx(i64 %t9828, i64 %t9826, ptr @.s251)
  %t9830 = getelementptr %List, ptr %t9825, i32 0, i32 2
  %t9831 = load ptr, ptr %t9830
  %t9832 = getelementptr i64, ptr %t9831, i64 %t9829
  %t9833 = load i64, ptr %t9832
  store i64 %t9833, ptr %v9424
  br label %endif9820
else9824:
  br label %endif9820
endif9820:
  %t9835 = load i64, ptr %v9452
  %t9836 = icmp eq i64 %t9835, 8
  br i1 %t9836, label %then9837, label %else9838
then9837:
  store i64 1, ptr %v9839
  call void @__niv_push(ptr %v9420, ptr %v9839, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9840 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9841 = load i64, ptr %v9424
  %t9842 = getelementptr %List, ptr %t9840, i32 0, i32 0
  %t9843 = load i64, ptr %t9842
  %t9844 = call i64 @__niv_idx(i64 %t9843, i64 %t9841, ptr @.s251)
  %t9845 = getelementptr %List, ptr %t9840, i32 0, i32 2
  %t9846 = load ptr, ptr %t9845
  %t9847 = getelementptr i64, ptr %t9846, i64 %t9844
  %t9848 = load i64, ptr %t9847
  store i64 %t9848, ptr %v9849
  call void @__niv_push(ptr %v9420, ptr %v9849, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9850 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9851 = load i64, ptr %v9424
  %t9852 = getelementptr %List, ptr %t9850, i32 0, i32 0
  %t9853 = load i64, ptr %t9852
  %t9854 = call i64 @__niv_idx(i64 %t9853, i64 %t9851, ptr @.s251)
  %t9855 = getelementptr %List, ptr %t9850, i32 0, i32 2
  %t9856 = load ptr, ptr %t9855
  %t9857 = getelementptr i64, ptr %t9856, i64 %t9854
  %t9858 = load i64, ptr %t9857
  %t9859 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9860 = load i64, ptr %t9859
  %t9861 = call i64 @__niv_idx(i64 %t9860, i64 %t9858, ptr @.s258)
  %t9862 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9863 = load ptr, ptr %t9862
  %t9864 = getelementptr i64, ptr %t9863, i64 %t9861
  %t9865 = load i64, ptr %t9864
  store i64 %t9865, ptr %v9866
  call void @__niv_push(ptr %v9420, ptr %v9866, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9867 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9868 = load i64, ptr %v9424
  %t9869 = getelementptr %List, ptr %t9867, i32 0, i32 0
  %t9870 = load i64, ptr %t9869
  %t9871 = call i64 @__niv_idx(i64 %t9870, i64 %t9868, ptr @.s251)
  %t9872 = getelementptr %List, ptr %t9867, i32 0, i32 2
  %t9873 = load ptr, ptr %t9872
  %t9874 = getelementptr i64, ptr %t9873, i64 %t9871
  %t9875 = load i64, ptr %t9874
  %t9876 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9877 = load i64, ptr %t9876
  %t9878 = call i64 @__niv_idx(i64 %t9877, i64 %t9875, ptr @.s258)
  %t9879 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9880 = load ptr, ptr %t9879
  %t9881 = getelementptr i64, ptr %t9880, i64 %t9878
  %t9882 = load i64, ptr %v9426
  store i64 %t9882, ptr %t9881
  %t9883 = load i64, ptr %v9424
  %t9885 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9883, i64 1)
  %t9884 = extractvalue { i64, i1 } %t9885, 0
  %t9886 = extractvalue { i64, i1 } %t9885, 1
  br i1 %t9886, label %szbad9887, label %szok9888
szbad9887:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9888:
  store i64 %t9884, ptr %v9424
  br label %endif9834
else9838:
  br label %endif9834
endif9834:
  %t9890 = load i64, ptr %v9452
  %t9891 = icmp eq i64 %t9890, 9
  br i1 %t9891, label %then9892, label %else9893
then9892:
  store i64 1, ptr %v9894
  call void @__niv_push(ptr %v9420, ptr %v9894, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9895 = load i64, ptr %v9439
  %t9896 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9897 = load i64, ptr %v9424
  %t9898 = getelementptr %List, ptr %t9896, i32 0, i32 0
  %t9899 = load i64, ptr %t9898
  %t9900 = call i64 @__niv_idx(i64 %t9899, i64 %t9897, ptr @.s251)
  %t9901 = getelementptr %List, ptr %t9896, i32 0, i32 2
  %t9902 = load ptr, ptr %t9901
  %t9903 = getelementptr i64, ptr %t9902, i64 %t9900
  %t9904 = load i64, ptr %t9903
  %t9906 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9895, i64 %t9904)
  %t9905 = extractvalue { i64, i1 } %t9906, 0
  %t9907 = extractvalue { i64, i1 } %t9906, 1
  br i1 %t9907, label %szbad9908, label %szok9909
szbad9908:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9909:
  store i64 %t9905, ptr %v9910
  call void @__niv_push(ptr %v9420, ptr %v9910, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9911 = load i64, ptr %v9439
  %t9912 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9913 = load i64, ptr %v9424
  %t9914 = getelementptr %List, ptr %t9912, i32 0, i32 0
  %t9915 = load i64, ptr %t9914
  %t9916 = call i64 @__niv_idx(i64 %t9915, i64 %t9913, ptr @.s251)
  %t9917 = getelementptr %List, ptr %t9912, i32 0, i32 2
  %t9918 = load ptr, ptr %t9917
  %t9919 = getelementptr i64, ptr %t9918, i64 %t9916
  %t9920 = load i64, ptr %t9919
  %t9922 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9911, i64 %t9920)
  %t9921 = extractvalue { i64, i1 } %t9922, 0
  %t9923 = extractvalue { i64, i1 } %t9922, 1
  br i1 %t9923, label %szbad9924, label %szok9925
szbad9924:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9925:
  %t9926 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9927 = load i64, ptr %t9926
  %t9928 = call i64 @__niv_idx(i64 %t9927, i64 %t9921, ptr @.s258)
  %t9929 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9930 = load ptr, ptr %t9929
  %t9931 = getelementptr i64, ptr %t9930, i64 %t9928
  %t9932 = load i64, ptr %t9931
  store i64 %t9932, ptr %v9933
  call void @__niv_push(ptr %v9420, ptr %v9933, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t9934 = load i64, ptr %v9439
  %t9935 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9936 = load i64, ptr %v9424
  %t9937 = getelementptr %List, ptr %t9935, i32 0, i32 0
  %t9938 = load i64, ptr %t9937
  %t9939 = call i64 @__niv_idx(i64 %t9938, i64 %t9936, ptr @.s251)
  %t9940 = getelementptr %List, ptr %t9935, i32 0, i32 2
  %t9941 = load ptr, ptr %t9940
  %t9942 = getelementptr i64, ptr %t9941, i64 %t9939
  %t9943 = load i64, ptr %t9942
  %t9945 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9934, i64 %t9943)
  %t9944 = extractvalue { i64, i1 } %t9945, 0
  %t9946 = extractvalue { i64, i1 } %t9945, 1
  br i1 %t9946, label %szbad9947, label %szok9948
szbad9947:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9948:
  %t9949 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9950 = load i64, ptr %t9949
  %t9951 = call i64 @__niv_idx(i64 %t9950, i64 %t9944, ptr @.s258)
  %t9952 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9953 = load ptr, ptr %t9952
  %t9954 = getelementptr i64, ptr %t9953, i64 %t9951
  %t9955 = load i64, ptr %v9426
  store i64 %t9955, ptr %t9954
  %t9956 = load i64, ptr %v9424
  %t9958 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9956, i64 1)
  %t9957 = extractvalue { i64, i1 } %t9958, 0
  %t9959 = extractvalue { i64, i1 } %t9958, 1
  br i1 %t9959, label %szbad9960, label %szok9961
szbad9960:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9961:
  store i64 %t9957, ptr %v9424
  br label %endif9889
else9893:
  br label %endif9889
endif9889:
  %t9963 = load i64, ptr %v9452
  %t9964 = icmp eq i64 %t9963, 10
  br i1 %t9964, label %then9965, label %else9966
then9965:
  %t9968 = load i64, ptr %v9439
  %t9969 = getelementptr %"S.Prog", ptr %v9382, i32 0, i32 1
  %t9970 = load i64, ptr %v9424
  %t9971 = getelementptr %List, ptr %t9969, i32 0, i32 0
  %t9972 = load i64, ptr %t9971
  %t9973 = call i64 @__niv_idx(i64 %t9972, i64 %t9970, ptr @.s251)
  %t9974 = getelementptr %List, ptr %t9969, i32 0, i32 2
  %t9975 = load ptr, ptr %t9974
  %t9976 = getelementptr i64, ptr %t9975, i64 %t9973
  %t9977 = load i64, ptr %t9976
  %t9979 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9968, i64 %t9977)
  %t9978 = extractvalue { i64, i1 } %t9979, 0
  %t9980 = extractvalue { i64, i1 } %t9979, 1
  br i1 %t9980, label %szbad9981, label %szok9982
szbad9981:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9982:
  %t9983 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t9984 = load i64, ptr %t9983
  %t9985 = call i64 @__niv_idx(i64 %t9984, i64 %t9978, ptr @.s258)
  %t9986 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t9987 = load ptr, ptr %t9986
  %t9988 = getelementptr i64, ptr %t9987, i64 %t9985
  %t9989 = load i64, ptr %t9988
  %t9990 = load i64, ptr %v9426
  %t9991 = icmp eq i64 %t9989, %t9990
  br i1 %t9991, label %then9992, label %else9993
then9992:
  store i1 true, ptr %v9453
  br label %endif9967
else9993:
  %t9994 = load i64, ptr %v9424
  %t9996 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t9994, i64 1)
  %t9995 = extractvalue { i64, i1 } %t9996, 0
  %t9997 = extractvalue { i64, i1 } %t9996, 1
  br i1 %t9997, label %szbad9998, label %szok9999
szbad9998:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok9999:
  store i64 %t9995, ptr %v9424
  br label %endif9967
endif9967:
  br label %endif9962
else9966:
  br label %endif9962
endif9962:
  %t10001 = load i1, ptr %v9453
  br i1 %t10001, label %then10002, label %else10003
then10002:
  store i1 false, ptr %v10004
  br label %head10005
head10005:
  %t10008 = load %List, ptr %v9420
  %t10009 = extractvalue %List %t10008, 0
  %t10010 = icmp sgt i64 %t10009, 0
  store i1 %t10010, ptr %v10011
  br i1 %t10010, label %rhs10012, label %done10013
rhs10012:
  %t10014 = load i1, ptr %v10004
  %t10015 = xor i1 %t10014, true
  store i1 %t10015, ptr %v10011
  br label %done10013
done10013:
  %t10016 = load i1, ptr %v10011
  br i1 %t10016, label %body10006, label %done10007
body10006:
  %t10017 = load %List, ptr %v9420
  %t10018 = extractvalue %List %t10017, 0
  store i64 %t10018, ptr %v10019
  %t10020 = load i64, ptr %v10019
  %t10022 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10020, i64 3)
  %t10021 = extractvalue { i64, i1 } %t10022, 0
  %t10023 = extractvalue { i64, i1 } %t10022, 1
  br i1 %t10023, label %szbad10024, label %szok10025
szbad10024:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10025:
  %t10026 = getelementptr %List, ptr %v9420, i32 0, i32 0
  %t10027 = load i64, ptr %t10026
  %t10028 = call i64 @__niv_idx(i64 %t10027, i64 %t10021, ptr @.s262)
  %t10029 = getelementptr %List, ptr %v9420, i32 0, i32 2
  %t10030 = load ptr, ptr %t10029
  %t10031 = getelementptr i64, ptr %t10030, i64 %t10028
  %t10032 = load i64, ptr %t10031
  store i64 %t10032, ptr %v10033
  %t10034 = load i64, ptr %v10019
  %t10036 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10034, i64 2)
  %t10035 = extractvalue { i64, i1 } %t10036, 0
  %t10037 = extractvalue { i64, i1 } %t10036, 1
  br i1 %t10037, label %szbad10038, label %szok10039
szbad10038:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10039:
  %t10040 = getelementptr %List, ptr %v9420, i32 0, i32 0
  %t10041 = load i64, ptr %t10040
  %t10042 = call i64 @__niv_idx(i64 %t10041, i64 %t10035, ptr @.s262)
  %t10043 = getelementptr %List, ptr %v9420, i32 0, i32 2
  %t10044 = load ptr, ptr %t10043
  %t10045 = getelementptr i64, ptr %t10044, i64 %t10042
  %t10046 = load i64, ptr %t10045
  store i64 %t10046, ptr %v10047
  %t10048 = load i64, ptr %v10019
  %t10050 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10048, i64 1)
  %t10049 = extractvalue { i64, i1 } %t10050, 0
  %t10051 = extractvalue { i64, i1 } %t10050, 1
  br i1 %t10051, label %szbad10052, label %szok10053
szbad10052:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10053:
  %t10054 = getelementptr %List, ptr %v9420, i32 0, i32 0
  %t10055 = load i64, ptr %t10054
  %t10056 = call i64 @__niv_idx(i64 %t10055, i64 %t10049, ptr @.s262)
  %t10057 = getelementptr %List, ptr %v9420, i32 0, i32 2
  %t10058 = load ptr, ptr %t10057
  %t10059 = getelementptr i64, ptr %t10058, i64 %t10056
  %t10060 = load i64, ptr %t10059
  store i64 %t10060, ptr %v10061
  %t10062 = load i64, ptr %v10019
  %t10064 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10062, i64 3)
  %t10063 = extractvalue { i64, i1 } %t10064, 0
  %t10065 = extractvalue { i64, i1 } %t10064, 1
  br i1 %t10065, label %szbad10066, label %szok10067
szbad10066:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10067:
  call void @__niv_truncate(ptr %v9420, i64 %t10063)
  %t10069 = load i64, ptr %v10033
  %t10070 = icmp eq i64 %t10069, 1
  br i1 %t10070, label %then10071, label %else10072
then10071:
  %t10073 = load i64, ptr %v10047
  %t10074 = getelementptr %List, ptr %v9405, i32 0, i32 0
  %t10075 = load i64, ptr %t10074
  %t10076 = call i64 @__niv_idx(i64 %t10075, i64 %t10073, ptr @.s258)
  %t10077 = getelementptr %List, ptr %v9405, i32 0, i32 2
  %t10078 = load ptr, ptr %t10077
  %t10079 = getelementptr i64, ptr %t10078, i64 %t10076
  %t10080 = load i64, ptr %v10061
  store i64 %t10080, ptr %t10079
  br label %endif10068
else10072:
  %t10081 = load i64, ptr %v10047
  store i64 %t10081, ptr %v9424
  %t10082 = load i64, ptr %v10061
  store i64 %t10082, ptr %v9426
  store i1 true, ptr %v10004
  br label %endif10068
endif10068:
  br label %head10005
done10007:
  %t10084 = load i1, ptr %v10004
  %t10085 = xor i1 %t10084, true
  br i1 %t10085, label %then10086, label %else10087
then10086:
  store %List zeroinitializer, ptr %v10088
  %t10089 = load %List, ptr %v10088
  %t10090 = call %List @"clone.List_of_Int"(%List %t10089)
  ret %List %t10090
else10087:
  br label %endif10083
endif10083:
  br label %endif10000
else10003:
  br label %endif10000
endif10000:
  br label %head9440
done9442:
  store %List zeroinitializer, ptr %v10091
  %t10092 = load %List, ptr %v10091
  %t10093 = call %List @"clone.List_of_Int"(%List %t10092)
  ret %List %t10093
}
define %List @"nv.re_at"(%"S.Prog" %a0, %List %a1, i64 %a2) {
entry:
  %v10094 = alloca %"S.Prog"
  %v10095 = alloca %List
  %v10096 = alloca i64
  %v10098 = alloca i64
  %v10110 = alloca %List
  %v10125 = alloca %List
  store %"S.Prog" %a0, ptr %v10094
  store %List %a1, ptr %v10095
  store i64 %a2, ptr %v10096
  br label %start
start:
  %t10097 = load i64, ptr %v10096
  store i64 %t10097, ptr %v10098
  br label %head10099
head10099:
  %t10102 = load i64, ptr %v10098
  %t10103 = load %List, ptr %v10095
  %t10104 = extractvalue %List %t10103, 0
  %t10105 = icmp sle i64 %t10102, %t10104
  br i1 %t10105, label %body10100, label %done10101
body10100:
  %t10106 = load %"S.Prog", ptr %v10094
  %t10107 = load %List, ptr %v10095
  %t10108 = load i64, ptr %v10098
  %t10109 = call %List @"nv.re_run"(%"S.Prog" %t10106, %List %t10107, i64 %t10108)
  store %List %t10109, ptr %v10110
  %t10112 = load %List, ptr %v10110
  %t10113 = extractvalue %List %t10112, 0
  %t10114 = icmp sgt i64 %t10113, 0
  br i1 %t10114, label %then10115, label %else10116
then10115:
  %t10117 = load %List, ptr %v10110
  %t10118 = call %List @"clone.List_of_Int"(%List %t10117)
  ret %List %t10118
else10116:
  br label %endif10111
endif10111:
  %t10119 = load i64, ptr %v10098
  %t10121 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10119, i64 1)
  %t10120 = extractvalue { i64, i1 } %t10121, 0
  %t10122 = extractvalue { i64, i1 } %t10121, 1
  br i1 %t10122, label %szbad10123, label %szok10124
szbad10123:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10124:
  store i64 %t10120, ptr %v10098
  br label %head10099
done10101:
  store %List zeroinitializer, ptr %v10125
  %t10126 = load %List, ptr %v10125
  %t10127 = call %List @"clone.List_of_Int"(%List %t10126)
  ret %List %t10127
}
define %List @"nv.re_codes"(ptr %a0) {
entry:
  %v10128 = alloca ptr
  %v10129 = alloca %List
  %v10131 = alloca %List
  %v10135 = alloca i64
  %v10144 = alloca i32
  %v10147 = alloca i64
  store ptr %a0, ptr %v10128
  br label %start
start:
  store %List zeroinitializer, ptr %v10129
  %t10130 = load ptr, ptr %v10128
  call void @nv_chars(ptr %v10131, ptr %t10130)
  %t10132 = load %List, ptr %v10131
  %t10133 = extractvalue %List %t10132, 0
  %t10134 = extractvalue %List %t10132, 2
  store i64 0, ptr %v10135
  br label %fhead10136
fhead10136:
  %t10140 = load i64, ptr %v10135
  %t10141 = icmp slt i64 %t10140, %t10133
  br i1 %t10141, label %fbody10137, label %fdone10139
fbody10137:
  %t10142 = getelementptr i32, ptr %t10134, i64 %t10140
  %t10143 = load i32, ptr %t10142
  store i32 %t10143, ptr %v10144
  %t10145 = load i32, ptr %v10144
  %t10146 = zext i32 %t10145 to i64
  store i64 %t10146, ptr %v10147
  call void @__niv_push(ptr %v10129, ptr %v10147, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %fstep10138
fstep10138:
  %t10148 = load i64, ptr %v10135
  %t10149 = add i64 %t10148, 1
  store i64 %t10149, ptr %v10135
  br label %fhead10136
fdone10139:
  %t10150 = load %List, ptr %v10129
  %t10151 = call %List @"clone.List_of_Int"(%List %t10150)
  ret %List %t10151
}
define ptr @"nv.re_sub"(%List %a0, i64 %a1, i64 %a2) {
entry:
  %v10152 = alloca %List
  %v10153 = alloca i64
  %v10154 = alloca i64
  %v10155 = alloca %List
  %v10158 = alloca i64
  %v10159 = alloca i64
  %v10177 = alloca ptr
  store %List %a0, ptr %v10152
  store i64 %a1, ptr %v10153
  store i64 %a2, ptr %v10154
  br label %start
start:
  store %List zeroinitializer, ptr %v10155
  %t10156 = load i64, ptr %v10153
  %t10157 = load i64, ptr %v10154
  store i64 %t10156, ptr %v10158
  store i64 %t10157, ptr %v10159
  br label %chead10160
chead10160:
  %t10164 = load i64, ptr %v10158
  %t10165 = load i64, ptr %v10159
  %t10166 = icmp slt i64 %t10164, %t10165
  br i1 %t10166, label %cbody10161, label %cdone10163
cbody10161:
  %t10167 = load i64, ptr %v10158
  %t10168 = getelementptr %List, ptr %v10152, i32 0, i32 0
  %t10169 = load i64, ptr %t10168
  %t10170 = call i64 @__niv_idx(i64 %t10169, i64 %t10167, ptr @.s259)
  %t10171 = getelementptr %List, ptr %v10152, i32 0, i32 2
  %t10172 = load ptr, ptr %t10171
  %t10173 = getelementptr i64, ptr %t10172, i64 %t10170
  %t10174 = load i64, ptr %t10173
  %t10175 = trunc i64 %t10174 to i32
  %t10176 = call ptr @nv_chr_str(i32 %t10175)
  store ptr %t10176, ptr %v10177
  call void @__niv_push(ptr %v10155, ptr %v10177, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep10162
cstep10162:
  %t10178 = load i64, ptr %v10158
  %t10179 = add i64 %t10178, 1
  store i64 %t10179, ptr %v10158
  br label %chead10160
cdone10163:
  %t10180 = load %List, ptr %v10155
  %t10181 = call ptr @"join.String"(%List %t10180, ptr @.s2)
  ret ptr %t10181
}
define %List @"nv.re_all"(%"S.Prog" %a0, %List %a1) {
entry:
  %v10182 = alloca %"S.Prog"
  %v10183 = alloca %List
  %v10184 = alloca %List
  %v10185 = alloca i64
  %v10197 = alloca %List
  %v10206 = alloca %List
  store %"S.Prog" %a0, ptr %v10182
  store %List %a1, ptr %v10183
  br label %start
start:
  store %List zeroinitializer, ptr %v10184
  store i64 0, ptr %v10185
  br label %head10186
head10186:
  %t10189 = load i64, ptr %v10185
  %t10190 = load %List, ptr %v10183
  %t10191 = extractvalue %List %t10190, 0
  %t10192 = icmp sle i64 %t10189, %t10191
  br i1 %t10192, label %body10187, label %done10188
body10187:
  %t10193 = load %"S.Prog", ptr %v10182
  %t10194 = load %List, ptr %v10183
  %t10195 = load i64, ptr %v10185
  %t10196 = call %List @"nv.re_at"(%"S.Prog" %t10193, %List %t10194, i64 %t10195)
  store %List %t10196, ptr %v10197
  %t10199 = load %List, ptr %v10197
  %t10200 = extractvalue %List %t10199, 0
  %t10201 = icmp eq i64 %t10200, 0
  br i1 %t10201, label %then10202, label %else10203
then10202:
  br label %done10188
else10203:
  br label %endif10198
endif10198:
  %t10204 = load %List, ptr %v10197
  %t10205 = call %List @"clone.List_of_Int"(%List %t10204)
  store %List %t10205, ptr %v10206
  call void @__niv_push(ptr %v10184, ptr %v10206, i64 ptrtoint (ptr getelementptr (%List, ptr null, i32 1) to i64))
  %t10208 = getelementptr %List, ptr %v10197, i32 0, i32 0
  %t10209 = load i64, ptr %t10208
  %t10210 = call i64 @__niv_idx(i64 %t10209, i64 1, ptr @.s186)
  %t10211 = getelementptr %List, ptr %v10197, i32 0, i32 2
  %t10212 = load ptr, ptr %t10211
  %t10213 = getelementptr i64, ptr %t10212, i64 %t10210
  %t10214 = load i64, ptr %t10213
  %t10215 = getelementptr %List, ptr %v10197, i32 0, i32 0
  %t10216 = load i64, ptr %t10215
  %t10217 = call i64 @__niv_idx(i64 %t10216, i64 0, ptr @.s186)
  %t10218 = getelementptr %List, ptr %v10197, i32 0, i32 2
  %t10219 = load ptr, ptr %t10218
  %t10220 = getelementptr i64, ptr %t10219, i64 %t10217
  %t10221 = load i64, ptr %t10220
  %t10222 = icmp eq i64 %t10214, %t10221
  br i1 %t10222, label %then10223, label %else10224
then10223:
  %t10225 = getelementptr %List, ptr %v10197, i32 0, i32 0
  %t10226 = load i64, ptr %t10225
  %t10227 = call i64 @__niv_idx(i64 %t10226, i64 1, ptr @.s186)
  %t10228 = getelementptr %List, ptr %v10197, i32 0, i32 2
  %t10229 = load ptr, ptr %t10228
  %t10230 = getelementptr i64, ptr %t10229, i64 %t10227
  %t10231 = load i64, ptr %t10230
  %t10233 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10231, i64 1)
  %t10232 = extractvalue { i64, i1 } %t10233, 0
  %t10234 = extractvalue { i64, i1 } %t10233, 1
  br i1 %t10234, label %szbad10235, label %szok10236
szbad10235:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10236:
  store i64 %t10232, ptr %v10185
  br label %endif10207
else10224:
  %t10237 = getelementptr %List, ptr %v10197, i32 0, i32 0
  %t10238 = load i64, ptr %t10237
  %t10239 = call i64 @__niv_idx(i64 %t10238, i64 1, ptr @.s186)
  %t10240 = getelementptr %List, ptr %v10197, i32 0, i32 2
  %t10241 = load ptr, ptr %t10240
  %t10242 = getelementptr i64, ptr %t10241, i64 %t10239
  %t10243 = load i64, ptr %t10242
  store i64 %t10243, ptr %v10185
  br label %endif10207
endif10207:
  br label %head10186
done10188:
  %t10244 = load %List, ptr %v10184
  %t10245 = call %List @"clone.List_of_List_of_Int"(%List %t10244)
  ret %List %t10245
}
define i1 @"nv.regex_matches"(ptr %a0, ptr %a1) {
entry:
  %v10246 = alloca ptr
  %v10247 = alloca ptr
  %v10250 = alloca %"S.Prog"
  %v10255 = alloca %List
  store ptr %a0, ptr %v10246
  store ptr %a1, ptr %v10247
  br label %start
start:
  %t10248 = load ptr, ptr %v10246
  %t10249 = call %"S.Prog" @"nv.re_new"(ptr @.s263, ptr %t10248)
  store %"S.Prog" %t10249, ptr %v10250
  %t10251 = load %"S.Prog", ptr %v10250
  %t10252 = load ptr, ptr %v10247
  %t10253 = call %List @"nv.re_codes"(ptr %t10252)
  %t10254 = call %List @"nv.re_at"(%"S.Prog" %t10251, %List %t10253, i64 0)
  store %List %t10254, ptr %v10255
  %t10256 = load %List, ptr %v10255
  %t10257 = extractvalue %List %t10256, 0
  %t10258 = icmp sgt i64 %t10257, 0
  ret i1 %t10258
}
define { i8, ptr } @"nv.regex_find"(ptr %a0, ptr %a1) {
entry:
  %v10259 = alloca ptr
  %v10260 = alloca ptr
  %v10263 = alloca %"S.Prog"
  %v10266 = alloca %List
  %v10270 = alloca %List
  store ptr %a0, ptr %v10259
  store ptr %a1, ptr %v10260
  br label %start
start:
  %t10261 = load ptr, ptr %v10259
  %t10262 = call %"S.Prog" @"nv.re_new"(ptr @.s264, ptr %t10261)
  store %"S.Prog" %t10262, ptr %v10263
  %t10264 = load ptr, ptr %v10260
  %t10265 = call %List @"nv.re_codes"(ptr %t10264)
  store %List %t10265, ptr %v10266
  %t10267 = load %"S.Prog", ptr %v10263
  %t10268 = load %List, ptr %v10266
  %t10269 = call %List @"nv.re_at"(%"S.Prog" %t10267, %List %t10268, i64 0)
  store %List %t10269, ptr %v10270
  %t10272 = load %List, ptr %v10270
  %t10273 = extractvalue %List %t10272, 0
  %t10274 = icmp eq i64 %t10273, 0
  br i1 %t10274, label %then10275, label %else10276
then10275:
  %t10277 = insertvalue { i8, ptr } undef, i8 0, 0
  %t10278 = insertvalue { i8, ptr } %t10277, ptr @.s2, 1
  ret { i8, ptr } %t10278
else10276:
  br label %endif10271
endif10271:
  %t10279 = load %List, ptr %v10266
  %t10280 = getelementptr %List, ptr %v10270, i32 0, i32 0
  %t10281 = load i64, ptr %t10280
  %t10282 = call i64 @__niv_idx(i64 %t10281, i64 0, ptr @.s186)
  %t10283 = getelementptr %List, ptr %v10270, i32 0, i32 2
  %t10284 = load ptr, ptr %t10283
  %t10285 = getelementptr i64, ptr %t10284, i64 %t10282
  %t10286 = load i64, ptr %t10285
  %t10287 = getelementptr %List, ptr %v10270, i32 0, i32 0
  %t10288 = load i64, ptr %t10287
  %t10289 = call i64 @__niv_idx(i64 %t10288, i64 1, ptr @.s186)
  %t10290 = getelementptr %List, ptr %v10270, i32 0, i32 2
  %t10291 = load ptr, ptr %t10290
  %t10292 = getelementptr i64, ptr %t10291, i64 %t10289
  %t10293 = load i64, ptr %t10292
  %t10294 = call ptr @"nv.re_sub"(%List %t10279, i64 %t10286, i64 %t10293)
  %t10295 = insertvalue { i8, ptr } undef, i8 1, 0
  %t10296 = insertvalue { i8, ptr } %t10295, ptr %t10294, 1
  ret { i8, ptr } %t10296
}
define %List @"nv.regex_find_all"(ptr %a0, ptr %a1) {
entry:
  %v10297 = alloca ptr
  %v10298 = alloca ptr
  %v10301 = alloca %"S.Prog"
  %v10304 = alloca %List
  %v10305 = alloca %List
  %v10311 = alloca i64
  %v10320 = alloca %List
  %v10337 = alloca ptr
  store ptr %a0, ptr %v10297
  store ptr %a1, ptr %v10298
  br label %start
start:
  %t10299 = load ptr, ptr %v10297
  %t10300 = call %"S.Prog" @"nv.re_new"(ptr @.s265, ptr %t10299)
  store %"S.Prog" %t10300, ptr %v10301
  %t10302 = load ptr, ptr %v10298
  %t10303 = call %List @"nv.re_codes"(ptr %t10302)
  store %List %t10303, ptr %v10304
  store %List zeroinitializer, ptr %v10305
  %t10306 = load %"S.Prog", ptr %v10301
  %t10307 = load %List, ptr %v10304
  %t10308 = call %List @"nv.re_all"(%"S.Prog" %t10306, %List %t10307)
  %t10309 = extractvalue %List %t10308, 0
  %t10310 = extractvalue %List %t10308, 2
  store i64 0, ptr %v10311
  br label %fhead10312
fhead10312:
  %t10316 = load i64, ptr %v10311
  %t10317 = icmp slt i64 %t10316, %t10309
  br i1 %t10317, label %fbody10313, label %fdone10315
fbody10313:
  %t10318 = getelementptr %List, ptr %t10310, i64 %t10316
  %t10319 = load %List, ptr %t10318
  store %List %t10319, ptr %v10320
  %t10321 = load %List, ptr %v10304
  %t10322 = getelementptr %List, ptr %v10320, i32 0, i32 0
  %t10323 = load i64, ptr %t10322
  %t10324 = call i64 @__niv_idx(i64 %t10323, i64 0, ptr @.s186)
  %t10325 = getelementptr %List, ptr %v10320, i32 0, i32 2
  %t10326 = load ptr, ptr %t10325
  %t10327 = getelementptr i64, ptr %t10326, i64 %t10324
  %t10328 = load i64, ptr %t10327
  %t10329 = getelementptr %List, ptr %v10320, i32 0, i32 0
  %t10330 = load i64, ptr %t10329
  %t10331 = call i64 @__niv_idx(i64 %t10330, i64 1, ptr @.s186)
  %t10332 = getelementptr %List, ptr %v10320, i32 0, i32 2
  %t10333 = load ptr, ptr %t10332
  %t10334 = getelementptr i64, ptr %t10333, i64 %t10331
  %t10335 = load i64, ptr %t10334
  %t10336 = call ptr @"nv.re_sub"(%List %t10321, i64 %t10328, i64 %t10335)
  store ptr %t10336, ptr %v10337
  call void @__niv_push(ptr %v10305, ptr %v10337, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep10314
fstep10314:
  %t10338 = load i64, ptr %v10311
  %t10339 = add i64 %t10338, 1
  store i64 %t10339, ptr %v10311
  br label %fhead10312
fdone10315:
  %t10340 = load %List, ptr %v10305
  %t10341 = call %List @"clone.List_of_String"(%List %t10340)
  ret %List %t10341
}
define { i8, %List } @"nv.regex_groups"(ptr %a0, ptr %a1) {
entry:
  %v10342 = alloca ptr
  %v10343 = alloca ptr
  %v10346 = alloca %"S.Prog"
  %v10349 = alloca %List
  %v10353 = alloca %List
  %v10362 = alloca %List
  %v10370 = alloca i64
  %v10371 = alloca i64
  %v10394 = alloca i1
  %v10452 = alloca ptr
  %v10453 = alloca ptr
  store ptr %a0, ptr %v10342
  store ptr %a1, ptr %v10343
  br label %start
start:
  %t10344 = load ptr, ptr %v10342
  %t10345 = call %"S.Prog" @"nv.re_new"(ptr @.s266, ptr %t10344)
  store %"S.Prog" %t10345, ptr %v10346
  %t10347 = load ptr, ptr %v10343
  %t10348 = call %List @"nv.re_codes"(ptr %t10347)
  store %List %t10348, ptr %v10349
  %t10350 = load %"S.Prog", ptr %v10346
  %t10351 = load %List, ptr %v10349
  %t10352 = call %List @"nv.re_at"(%"S.Prog" %t10350, %List %t10351, i64 0)
  store %List %t10352, ptr %v10353
  %t10355 = load %List, ptr %v10353
  %t10356 = extractvalue %List %t10355, 0
  %t10357 = icmp eq i64 %t10356, 0
  br i1 %t10357, label %then10358, label %else10359
then10358:
  %t10360 = insertvalue { i8, %List } undef, i8 0, 0
  %t10361 = insertvalue { i8, %List } %t10360, %List zeroinitializer, 1
  ret { i8, %List } %t10361
else10359:
  br label %endif10354
endif10354:
  store %List zeroinitializer, ptr %v10362
  %t10363 = getelementptr %"S.Prog", ptr %v10346, i32 0, i32 6
  %t10364 = load i64, ptr %t10363
  %t10366 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10364, i64 1)
  %t10365 = extractvalue { i64, i1 } %t10366, 0
  %t10367 = extractvalue { i64, i1 } %t10366, 1
  br i1 %t10367, label %szbad10368, label %szok10369
szbad10368:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10369:
  store i64 1, ptr %v10370
  store i64 %t10365, ptr %v10371
  br label %chead10372
chead10372:
  %t10376 = load i64, ptr %v10370
  %t10377 = load i64, ptr %v10371
  %t10378 = icmp slt i64 %t10376, %t10377
  br i1 %t10378, label %cbody10373, label %cdone10375
cbody10373:
  %t10380 = load i64, ptr %v10370
  %t10382 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10380)
  %t10381 = extractvalue { i64, i1 } %t10382, 0
  %t10383 = extractvalue { i64, i1 } %t10382, 1
  br i1 %t10383, label %szbad10384, label %szok10385
szbad10384:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10385:
  %t10386 = getelementptr %List, ptr %v10353, i32 0, i32 0
  %t10387 = load i64, ptr %t10386
  %t10388 = call i64 @__niv_idx(i64 %t10387, i64 %t10381, ptr @.s186)
  %t10389 = getelementptr %List, ptr %v10353, i32 0, i32 2
  %t10390 = load ptr, ptr %t10389
  %t10391 = getelementptr i64, ptr %t10390, i64 %t10388
  %t10392 = load i64, ptr %t10391
  %t10393 = icmp sge i64 %t10392, 0
  store i1 %t10393, ptr %v10394
  br i1 %t10393, label %rhs10395, label %done10396
rhs10395:
  %t10397 = load i64, ptr %v10370
  %t10399 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10397)
  %t10398 = extractvalue { i64, i1 } %t10399, 0
  %t10400 = extractvalue { i64, i1 } %t10399, 1
  br i1 %t10400, label %szbad10401, label %szok10402
szbad10401:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10402:
  %t10404 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10398, i64 1)
  %t10403 = extractvalue { i64, i1 } %t10404, 0
  %t10405 = extractvalue { i64, i1 } %t10404, 1
  br i1 %t10405, label %szbad10406, label %szok10407
szbad10406:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10407:
  %t10408 = getelementptr %List, ptr %v10353, i32 0, i32 0
  %t10409 = load i64, ptr %t10408
  %t10410 = call i64 @__niv_idx(i64 %t10409, i64 %t10403, ptr @.s186)
  %t10411 = getelementptr %List, ptr %v10353, i32 0, i32 2
  %t10412 = load ptr, ptr %t10411
  %t10413 = getelementptr i64, ptr %t10412, i64 %t10410
  %t10414 = load i64, ptr %t10413
  %t10415 = icmp sge i64 %t10414, 0
  store i1 %t10415, ptr %v10394
  br label %done10396
done10396:
  %t10416 = load i1, ptr %v10394
  br i1 %t10416, label %then10417, label %else10418
then10417:
  %t10419 = load %List, ptr %v10349
  %t10420 = load i64, ptr %v10370
  %t10422 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10420)
  %t10421 = extractvalue { i64, i1 } %t10422, 0
  %t10423 = extractvalue { i64, i1 } %t10422, 1
  br i1 %t10423, label %szbad10424, label %szok10425
szbad10424:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10425:
  %t10426 = getelementptr %List, ptr %v10353, i32 0, i32 0
  %t10427 = load i64, ptr %t10426
  %t10428 = call i64 @__niv_idx(i64 %t10427, i64 %t10421, ptr @.s186)
  %t10429 = getelementptr %List, ptr %v10353, i32 0, i32 2
  %t10430 = load ptr, ptr %t10429
  %t10431 = getelementptr i64, ptr %t10430, i64 %t10428
  %t10432 = load i64, ptr %t10431
  %t10433 = load i64, ptr %v10370
  %t10435 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10433)
  %t10434 = extractvalue { i64, i1 } %t10435, 0
  %t10436 = extractvalue { i64, i1 } %t10435, 1
  br i1 %t10436, label %szbad10437, label %szok10438
szbad10437:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10438:
  %t10440 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10434, i64 1)
  %t10439 = extractvalue { i64, i1 } %t10440, 0
  %t10441 = extractvalue { i64, i1 } %t10440, 1
  br i1 %t10441, label %szbad10442, label %szok10443
szbad10442:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10443:
  %t10444 = getelementptr %List, ptr %v10353, i32 0, i32 0
  %t10445 = load i64, ptr %t10444
  %t10446 = call i64 @__niv_idx(i64 %t10445, i64 %t10439, ptr @.s186)
  %t10447 = getelementptr %List, ptr %v10353, i32 0, i32 2
  %t10448 = load ptr, ptr %t10447
  %t10449 = getelementptr i64, ptr %t10448, i64 %t10446
  %t10450 = load i64, ptr %t10449
  %t10451 = call ptr @"nv.re_sub"(%List %t10419, i64 %t10432, i64 %t10450)
  store ptr %t10451, ptr %v10452
  call void @__niv_push(ptr %v10362, ptr %v10452, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10379
else10418:
  store ptr @.s2, ptr %v10453
  call void @__niv_push(ptr %v10362, ptr %v10453, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10379
endif10379:
  br label %cstep10374
cstep10374:
  %t10454 = load i64, ptr %v10370
  %t10455 = add i64 %t10454, 1
  store i64 %t10455, ptr %v10370
  br label %chead10372
cdone10375:
  %t10456 = load %List, ptr %v10362
  %t10457 = call %List @"clone.List_of_String"(%List %t10456)
  %t10458 = insertvalue { i8, %List } undef, i8 1, 0
  %t10459 = insertvalue { i8, %List } %t10458, %List %t10457, 1
  ret { i8, %List } %t10459
}
define ptr @"nv.regex_replace"(ptr %a0, ptr %a1, ptr %a2) {
entry:
  %v10460 = alloca ptr
  %v10461 = alloca ptr
  %v10462 = alloca ptr
  %v10465 = alloca %"S.Prog"
  %v10468 = alloca %List
  %v10471 = alloca %List
  %v10472 = alloca %List
  %v10473 = alloca i64
  %v10479 = alloca i64
  %v10488 = alloca %List
  %v10499 = alloca ptr
  %v10500 = alloca i64
  %v10518 = alloca i1
  %v10531 = alloca i1
  %v10549 = alloca i1
  %v10587 = alloca i64
  %v10609 = alloca ptr
  %v10614 = alloca i1
  %v10632 = alloca i1
  %v10690 = alloca ptr
  %v10707 = alloca ptr
  %v10728 = alloca ptr
  store ptr %a0, ptr %v10460
  store ptr %a1, ptr %v10461
  store ptr %a2, ptr %v10462
  br label %start
start:
  %t10463 = load ptr, ptr %v10460
  %t10464 = call %"S.Prog" @"nv.re_new"(ptr @.s267, ptr %t10463)
  store %"S.Prog" %t10464, ptr %v10465
  %t10466 = load ptr, ptr %v10461
  %t10467 = call %List @"nv.re_codes"(ptr %t10466)
  store %List %t10467, ptr %v10468
  %t10469 = load ptr, ptr %v10462
  %t10470 = call %List @"nv.re_codes"(ptr %t10469)
  store %List %t10470, ptr %v10471
  store %List zeroinitializer, ptr %v10472
  store i64 0, ptr %v10473
  %t10474 = load %"S.Prog", ptr %v10465
  %t10475 = load %List, ptr %v10468
  %t10476 = call %List @"nv.re_all"(%"S.Prog" %t10474, %List %t10475)
  %t10477 = extractvalue %List %t10476, 0
  %t10478 = extractvalue %List %t10476, 2
  store i64 0, ptr %v10479
  br label %fhead10480
fhead10480:
  %t10484 = load i64, ptr %v10479
  %t10485 = icmp slt i64 %t10484, %t10477
  br i1 %t10485, label %fbody10481, label %fdone10483
fbody10481:
  %t10486 = getelementptr %List, ptr %t10478, i64 %t10484
  %t10487 = load %List, ptr %t10486
  store %List %t10487, ptr %v10488
  %t10489 = load %List, ptr %v10468
  %t10490 = load i64, ptr %v10473
  %t10491 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10492 = load i64, ptr %t10491
  %t10493 = call i64 @__niv_idx(i64 %t10492, i64 0, ptr @.s186)
  %t10494 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10495 = load ptr, ptr %t10494
  %t10496 = getelementptr i64, ptr %t10495, i64 %t10493
  %t10497 = load i64, ptr %t10496
  %t10498 = call ptr @"nv.re_sub"(%List %t10489, i64 %t10490, i64 %t10497)
  store ptr %t10498, ptr %v10499
  call void @__niv_push(ptr %v10472, ptr %v10499, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  store i64 0, ptr %v10500
  br label %head10501
head10501:
  %t10504 = load i64, ptr %v10500
  %t10505 = load %List, ptr %v10471
  %t10506 = extractvalue %List %t10505, 0
  %t10507 = icmp slt i64 %t10504, %t10506
  br i1 %t10507, label %body10502, label %done10503
body10502:
  %t10509 = load i64, ptr %v10500
  %t10510 = getelementptr %List, ptr %v10471, i32 0, i32 0
  %t10511 = load i64, ptr %t10510
  %t10512 = call i64 @__niv_idx(i64 %t10511, i64 %t10509, ptr @.s231)
  %t10513 = getelementptr %List, ptr %v10471, i32 0, i32 2
  %t10514 = load ptr, ptr %t10513
  %t10515 = getelementptr i64, ptr %t10514, i64 %t10512
  %t10516 = load i64, ptr %t10515
  %t10517 = icmp eq i64 %t10516, 36
  store i1 %t10517, ptr %v10518
  br i1 %t10517, label %rhs10519, label %done10520
rhs10519:
  %t10521 = load i64, ptr %v10500
  %t10523 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10521, i64 1)
  %t10522 = extractvalue { i64, i1 } %t10523, 0
  %t10524 = extractvalue { i64, i1 } %t10523, 1
  br i1 %t10524, label %szbad10525, label %szok10526
szbad10525:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10526:
  %t10527 = load %List, ptr %v10471
  %t10528 = extractvalue %List %t10527, 0
  %t10529 = icmp slt i64 %t10522, %t10528
  store i1 %t10529, ptr %v10518
  br label %done10520
done10520:
  %t10530 = load i1, ptr %v10518
  store i1 %t10530, ptr %v10531
  br i1 %t10530, label %rhs10532, label %done10533
rhs10532:
  %t10534 = load i64, ptr %v10500
  %t10536 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10534, i64 1)
  %t10535 = extractvalue { i64, i1 } %t10536, 0
  %t10537 = extractvalue { i64, i1 } %t10536, 1
  br i1 %t10537, label %szbad10538, label %szok10539
szbad10538:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10539:
  %t10540 = getelementptr %List, ptr %v10471, i32 0, i32 0
  %t10541 = load i64, ptr %t10540
  %t10542 = call i64 @__niv_idx(i64 %t10541, i64 %t10535, ptr @.s231)
  %t10543 = getelementptr %List, ptr %v10471, i32 0, i32 2
  %t10544 = load ptr, ptr %t10543
  %t10545 = getelementptr i64, ptr %t10544, i64 %t10542
  %t10546 = load i64, ptr %t10545
  %t10547 = icmp sge i64 %t10546, 48
  store i1 %t10547, ptr %v10531
  br label %done10533
done10533:
  %t10548 = load i1, ptr %v10531
  store i1 %t10548, ptr %v10549
  br i1 %t10548, label %rhs10550, label %done10551
rhs10550:
  %t10552 = load i64, ptr %v10500
  %t10554 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10552, i64 1)
  %t10553 = extractvalue { i64, i1 } %t10554, 0
  %t10555 = extractvalue { i64, i1 } %t10554, 1
  br i1 %t10555, label %szbad10556, label %szok10557
szbad10556:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10557:
  %t10558 = getelementptr %List, ptr %v10471, i32 0, i32 0
  %t10559 = load i64, ptr %t10558
  %t10560 = call i64 @__niv_idx(i64 %t10559, i64 %t10553, ptr @.s231)
  %t10561 = getelementptr %List, ptr %v10471, i32 0, i32 2
  %t10562 = load ptr, ptr %t10561
  %t10563 = getelementptr i64, ptr %t10562, i64 %t10560
  %t10564 = load i64, ptr %t10563
  %t10565 = icmp sle i64 %t10564, 57
  store i1 %t10565, ptr %v10549
  br label %done10551
done10551:
  %t10566 = load i1, ptr %v10549
  br i1 %t10566, label %then10567, label %else10568
then10567:
  %t10569 = load i64, ptr %v10500
  %t10571 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10569, i64 1)
  %t10570 = extractvalue { i64, i1 } %t10571, 0
  %t10572 = extractvalue { i64, i1 } %t10571, 1
  br i1 %t10572, label %szbad10573, label %szok10574
szbad10573:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10574:
  %t10575 = getelementptr %List, ptr %v10471, i32 0, i32 0
  %t10576 = load i64, ptr %t10575
  %t10577 = call i64 @__niv_idx(i64 %t10576, i64 %t10570, ptr @.s231)
  %t10578 = getelementptr %List, ptr %v10471, i32 0, i32 2
  %t10579 = load ptr, ptr %t10578
  %t10580 = getelementptr i64, ptr %t10579, i64 %t10577
  %t10581 = load i64, ptr %t10580
  %t10583 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10581, i64 48)
  %t10582 = extractvalue { i64, i1 } %t10583, 0
  %t10584 = extractvalue { i64, i1 } %t10583, 1
  br i1 %t10584, label %szbad10585, label %szok10586
szbad10585:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10586:
  store i64 %t10582, ptr %v10587
  %t10589 = load i64, ptr %v10587
  %t10590 = icmp eq i64 %t10589, 0
  br i1 %t10590, label %then10591, label %else10592
then10591:
  %t10593 = load %List, ptr %v10468
  %t10594 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10595 = load i64, ptr %t10594
  %t10596 = call i64 @__niv_idx(i64 %t10595, i64 0, ptr @.s186)
  %t10597 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10598 = load ptr, ptr %t10597
  %t10599 = getelementptr i64, ptr %t10598, i64 %t10596
  %t10600 = load i64, ptr %t10599
  %t10601 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10602 = load i64, ptr %t10601
  %t10603 = call i64 @__niv_idx(i64 %t10602, i64 1, ptr @.s186)
  %t10604 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10605 = load ptr, ptr %t10604
  %t10606 = getelementptr i64, ptr %t10605, i64 %t10603
  %t10607 = load i64, ptr %t10606
  %t10608 = call ptr @"nv.re_sub"(%List %t10593, i64 %t10600, i64 %t10607)
  store ptr %t10608, ptr %v10609
  call void @__niv_push(ptr %v10472, ptr %v10609, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10588
else10592:
  %t10610 = load i64, ptr %v10587
  %t10611 = getelementptr %"S.Prog", ptr %v10465, i32 0, i32 6
  %t10612 = load i64, ptr %t10611
  %t10613 = icmp sle i64 %t10610, %t10612
  store i1 %t10613, ptr %v10614
  br i1 %t10613, label %rhs10615, label %done10616
rhs10615:
  %t10617 = load i64, ptr %v10587
  %t10619 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10617)
  %t10618 = extractvalue { i64, i1 } %t10619, 0
  %t10620 = extractvalue { i64, i1 } %t10619, 1
  br i1 %t10620, label %szbad10621, label %szok10622
szbad10621:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10622:
  %t10623 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10624 = load i64, ptr %t10623
  %t10625 = call i64 @__niv_idx(i64 %t10624, i64 %t10618, ptr @.s186)
  %t10626 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10627 = load ptr, ptr %t10626
  %t10628 = getelementptr i64, ptr %t10627, i64 %t10625
  %t10629 = load i64, ptr %t10628
  %t10630 = icmp sge i64 %t10629, 0
  store i1 %t10630, ptr %v10614
  br label %done10616
done10616:
  %t10631 = load i1, ptr %v10614
  store i1 %t10631, ptr %v10632
  br i1 %t10631, label %rhs10633, label %done10634
rhs10633:
  %t10635 = load i64, ptr %v10587
  %t10637 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10635)
  %t10636 = extractvalue { i64, i1 } %t10637, 0
  %t10638 = extractvalue { i64, i1 } %t10637, 1
  br i1 %t10638, label %szbad10639, label %szok10640
szbad10639:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10640:
  %t10642 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10636, i64 1)
  %t10641 = extractvalue { i64, i1 } %t10642, 0
  %t10643 = extractvalue { i64, i1 } %t10642, 1
  br i1 %t10643, label %szbad10644, label %szok10645
szbad10644:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10645:
  %t10646 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10647 = load i64, ptr %t10646
  %t10648 = call i64 @__niv_idx(i64 %t10647, i64 %t10641, ptr @.s186)
  %t10649 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10650 = load ptr, ptr %t10649
  %t10651 = getelementptr i64, ptr %t10650, i64 %t10648
  %t10652 = load i64, ptr %t10651
  %t10653 = icmp sge i64 %t10652, 0
  store i1 %t10653, ptr %v10632
  br label %done10634
done10634:
  %t10654 = load i1, ptr %v10632
  br i1 %t10654, label %then10655, label %else10656
then10655:
  %t10657 = load %List, ptr %v10468
  %t10658 = load i64, ptr %v10587
  %t10660 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10658)
  %t10659 = extractvalue { i64, i1 } %t10660, 0
  %t10661 = extractvalue { i64, i1 } %t10660, 1
  br i1 %t10661, label %szbad10662, label %szok10663
szbad10662:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10663:
  %t10664 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10665 = load i64, ptr %t10664
  %t10666 = call i64 @__niv_idx(i64 %t10665, i64 %t10659, ptr @.s186)
  %t10667 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10668 = load ptr, ptr %t10667
  %t10669 = getelementptr i64, ptr %t10668, i64 %t10666
  %t10670 = load i64, ptr %t10669
  %t10671 = load i64, ptr %v10587
  %t10673 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 2, i64 %t10671)
  %t10672 = extractvalue { i64, i1 } %t10673, 0
  %t10674 = extractvalue { i64, i1 } %t10673, 1
  br i1 %t10674, label %szbad10675, label %szok10676
szbad10675:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok10676:
  %t10678 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10672, i64 1)
  %t10677 = extractvalue { i64, i1 } %t10678, 0
  %t10679 = extractvalue { i64, i1 } %t10678, 1
  br i1 %t10679, label %szbad10680, label %szok10681
szbad10680:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10681:
  %t10682 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10683 = load i64, ptr %t10682
  %t10684 = call i64 @__niv_idx(i64 %t10683, i64 %t10677, ptr @.s186)
  %t10685 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10686 = load ptr, ptr %t10685
  %t10687 = getelementptr i64, ptr %t10686, i64 %t10684
  %t10688 = load i64, ptr %t10687
  %t10689 = call ptr @"nv.re_sub"(%List %t10657, i64 %t10670, i64 %t10688)
  store ptr %t10689, ptr %v10690
  call void @__niv_push(ptr %v10472, ptr %v10690, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10588
else10656:
  br label %endif10588
endif10588:
  %t10691 = load i64, ptr %v10500
  %t10693 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10691, i64 2)
  %t10692 = extractvalue { i64, i1 } %t10693, 0
  %t10694 = extractvalue { i64, i1 } %t10693, 1
  br i1 %t10694, label %szbad10695, label %szok10696
szbad10695:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10696:
  store i64 %t10692, ptr %v10500
  br label %endif10508
else10568:
  %t10697 = load i64, ptr %v10500
  %t10698 = getelementptr %List, ptr %v10471, i32 0, i32 0
  %t10699 = load i64, ptr %t10698
  %t10700 = call i64 @__niv_idx(i64 %t10699, i64 %t10697, ptr @.s231)
  %t10701 = getelementptr %List, ptr %v10471, i32 0, i32 2
  %t10702 = load ptr, ptr %t10701
  %t10703 = getelementptr i64, ptr %t10702, i64 %t10700
  %t10704 = load i64, ptr %t10703
  %t10705 = trunc i64 %t10704 to i32
  %t10706 = call ptr @nv_chr_str(i32 %t10705)
  store ptr %t10706, ptr %v10707
  call void @__niv_push(ptr %v10472, ptr %v10707, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t10708 = load i64, ptr %v10500
  %t10710 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10708, i64 1)
  %t10709 = extractvalue { i64, i1 } %t10710, 0
  %t10711 = extractvalue { i64, i1 } %t10710, 1
  br i1 %t10711, label %szbad10712, label %szok10713
szbad10712:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10713:
  store i64 %t10709, ptr %v10500
  br label %endif10508
endif10508:
  br label %head10501
done10503:
  %t10714 = getelementptr %List, ptr %v10488, i32 0, i32 0
  %t10715 = load i64, ptr %t10714
  %t10716 = call i64 @__niv_idx(i64 %t10715, i64 1, ptr @.s186)
  %t10717 = getelementptr %List, ptr %v10488, i32 0, i32 2
  %t10718 = load ptr, ptr %t10717
  %t10719 = getelementptr i64, ptr %t10718, i64 %t10716
  %t10720 = load i64, ptr %t10719
  store i64 %t10720, ptr %v10473
  br label %fstep10482
fstep10482:
  %t10721 = load i64, ptr %v10479
  %t10722 = add i64 %t10721, 1
  store i64 %t10722, ptr %v10479
  br label %fhead10480
fdone10483:
  %t10723 = load %List, ptr %v10468
  %t10724 = load i64, ptr %v10473
  %t10725 = load %List, ptr %v10468
  %t10726 = extractvalue %List %t10725, 0
  %t10727 = call ptr @"nv.re_sub"(%List %t10723, i64 %t10724, i64 %t10726)
  store ptr %t10727, ptr %v10728
  call void @__niv_push(ptr %v10472, ptr %v10728, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t10729 = load %List, ptr %v10472
  %t10730 = call ptr @"join.String"(%List %t10729, ptr @.s2)
  ret ptr %t10730
}
define %List @"nv.regex_split"(ptr %a0, ptr %a1) {
entry:
  %v10731 = alloca ptr
  %v10732 = alloca ptr
  %v10735 = alloca %"S.Prog"
  %v10738 = alloca %List
  %v10739 = alloca %List
  %v10740 = alloca i64
  %v10746 = alloca i64
  %v10755 = alloca %List
  %v10784 = alloca ptr
  %v10799 = alloca ptr
  store ptr %a0, ptr %v10731
  store ptr %a1, ptr %v10732
  br label %start
start:
  %t10733 = load ptr, ptr %v10731
  %t10734 = call %"S.Prog" @"nv.re_new"(ptr @.s268, ptr %t10733)
  store %"S.Prog" %t10734, ptr %v10735
  %t10736 = load ptr, ptr %v10732
  %t10737 = call %List @"nv.re_codes"(ptr %t10736)
  store %List %t10737, ptr %v10738
  store %List zeroinitializer, ptr %v10739
  store i64 0, ptr %v10740
  %t10741 = load %"S.Prog", ptr %v10735
  %t10742 = load %List, ptr %v10738
  %t10743 = call %List @"nv.re_all"(%"S.Prog" %t10741, %List %t10742)
  %t10744 = extractvalue %List %t10743, 0
  %t10745 = extractvalue %List %t10743, 2
  store i64 0, ptr %v10746
  br label %fhead10747
fhead10747:
  %t10751 = load i64, ptr %v10746
  %t10752 = icmp slt i64 %t10751, %t10744
  br i1 %t10752, label %fbody10748, label %fdone10750
fbody10748:
  %t10753 = getelementptr %List, ptr %t10745, i64 %t10751
  %t10754 = load %List, ptr %t10753
  store %List %t10754, ptr %v10755
  %t10757 = getelementptr %List, ptr %v10755, i32 0, i32 0
  %t10758 = load i64, ptr %t10757
  %t10759 = call i64 @__niv_idx(i64 %t10758, i64 1, ptr @.s186)
  %t10760 = getelementptr %List, ptr %v10755, i32 0, i32 2
  %t10761 = load ptr, ptr %t10760
  %t10762 = getelementptr i64, ptr %t10761, i64 %t10759
  %t10763 = load i64, ptr %t10762
  %t10764 = getelementptr %List, ptr %v10755, i32 0, i32 0
  %t10765 = load i64, ptr %t10764
  %t10766 = call i64 @__niv_idx(i64 %t10765, i64 0, ptr @.s186)
  %t10767 = getelementptr %List, ptr %v10755, i32 0, i32 2
  %t10768 = load ptr, ptr %t10767
  %t10769 = getelementptr i64, ptr %t10768, i64 %t10766
  %t10770 = load i64, ptr %t10769
  %t10771 = icmp eq i64 %t10763, %t10770
  br i1 %t10771, label %then10772, label %else10773
then10772:
  br label %fstep10749
else10773:
  br label %endif10756
endif10756:
  %t10774 = load %List, ptr %v10738
  %t10775 = load i64, ptr %v10740
  %t10776 = getelementptr %List, ptr %v10755, i32 0, i32 0
  %t10777 = load i64, ptr %t10776
  %t10778 = call i64 @__niv_idx(i64 %t10777, i64 0, ptr @.s186)
  %t10779 = getelementptr %List, ptr %v10755, i32 0, i32 2
  %t10780 = load ptr, ptr %t10779
  %t10781 = getelementptr i64, ptr %t10780, i64 %t10778
  %t10782 = load i64, ptr %t10781
  %t10783 = call ptr @"nv.re_sub"(%List %t10774, i64 %t10775, i64 %t10782)
  store ptr %t10783, ptr %v10784
  call void @__niv_push(ptr %v10739, ptr %v10784, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t10785 = getelementptr %List, ptr %v10755, i32 0, i32 0
  %t10786 = load i64, ptr %t10785
  %t10787 = call i64 @__niv_idx(i64 %t10786, i64 1, ptr @.s186)
  %t10788 = getelementptr %List, ptr %v10755, i32 0, i32 2
  %t10789 = load ptr, ptr %t10788
  %t10790 = getelementptr i64, ptr %t10789, i64 %t10787
  %t10791 = load i64, ptr %t10790
  store i64 %t10791, ptr %v10740
  br label %fstep10749
fstep10749:
  %t10792 = load i64, ptr %v10746
  %t10793 = add i64 %t10792, 1
  store i64 %t10793, ptr %v10746
  br label %fhead10747
fdone10750:
  %t10794 = load %List, ptr %v10738
  %t10795 = load i64, ptr %v10740
  %t10796 = load %List, ptr %v10738
  %t10797 = extractvalue %List %t10796, 0
  %t10798 = call ptr @"nv.re_sub"(%List %t10794, i64 %t10795, i64 %t10797)
  store ptr %t10798, ptr %v10799
  call void @__niv_push(ptr %v10739, ptr %v10799, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t10800 = load %List, ptr %v10739
  %t10801 = call %List @"clone.List_of_String"(%List %t10800)
  ret %List %t10801
}
define ptr @"nv.u_hex2"(i64 %a0) {
entry:
  %v10802 = alloca i64
  %v10803 = alloca ptr
  %v10805 = alloca %List
  %v10807 = alloca %List
  store i64 %a0, ptr %v10802
  br label %start
start:
  store ptr @.s269, ptr %v10803
  %t10804 = load ptr, ptr %v10803
  call void @nv_chars(ptr %v10805, ptr %t10804)
  %t10806 = load %List, ptr %v10805
  store %List %t10806, ptr %v10807
  %t10808 = load i64, ptr %v10802
  %t10810 = icmp eq i64 16, 0
  br i1 %t10810, label %div010811, label %divok10812
div010811:
  call void @__niv_div0()
  unreachable
divok10812:
  %t10809 = sdiv i64 %t10808, 16
  %t10813 = getelementptr %List, ptr %v10807, i32 0, i32 0
  %t10814 = load i64, ptr %t10813
  %t10815 = call i64 @__niv_idx(i64 %t10814, i64 %t10809, ptr @.s185)
  %t10816 = getelementptr %List, ptr %v10807, i32 0, i32 2
  %t10817 = load ptr, ptr %t10816
  %t10818 = getelementptr i32, ptr %t10817, i64 %t10815
  %t10819 = load i32, ptr %t10818
  %t10820 = call ptr @nv_chr_str(i32 %t10819)
  %t10821 = load i64, ptr %v10802
  %t10823 = icmp eq i64 16, 0
  br i1 %t10823, label %div010824, label %divok10825
div010824:
  call void @__niv_div0()
  unreachable
divok10825:
  %t10822 = srem i64 %t10821, 16
  %t10826 = getelementptr %List, ptr %v10807, i32 0, i32 0
  %t10827 = load i64, ptr %t10826
  %t10828 = call i64 @__niv_idx(i64 %t10827, i64 %t10822, ptr @.s185)
  %t10829 = getelementptr %List, ptr %v10807, i32 0, i32 2
  %t10830 = load ptr, ptr %t10829
  %t10831 = getelementptr i32, ptr %t10830, i64 %t10828
  %t10832 = load i32, ptr %t10831
  %t10833 = call ptr @nv_chr_str(i32 %t10832)
  %t10834 = call ptr @__niv_cat(ptr %t10820, ptr %t10833)
  ret ptr %t10834
}
define ptr @"nv.url_encode"(ptr %a0) {
entry:
  %v10835 = alloca ptr
  %v10836 = alloca %List
  %v10841 = alloca i64
  %v10850 = alloca i64
  %v10854 = alloca i1
  %v10860 = alloca i1
  %v10865 = alloca i1
  %v10872 = alloca i1
  %v10877 = alloca i1
  %v10884 = alloca i1
  %v10890 = alloca i1
  %v10896 = alloca i1
  %v10902 = alloca i1
  %v10913 = alloca ptr
  %v10917 = alloca ptr
  store ptr %a0, ptr %v10835
  br label %start
start:
  store %List zeroinitializer, ptr %v10836
  %t10837 = load ptr, ptr %v10835
  %t10838 = call %List @"nv.h_bytes"(ptr %t10837)
  %t10839 = extractvalue %List %t10838, 0
  %t10840 = extractvalue %List %t10838, 2
  store i64 0, ptr %v10841
  br label %fhead10842
fhead10842:
  %t10846 = load i64, ptr %v10841
  %t10847 = icmp slt i64 %t10846, %t10839
  br i1 %t10847, label %fbody10843, label %fdone10845
fbody10843:
  %t10848 = getelementptr i64, ptr %t10840, i64 %t10846
  %t10849 = load i64, ptr %t10848
  store i64 %t10849, ptr %v10850
  %t10852 = load i64, ptr %v10850
  %t10853 = icmp sge i64 %t10852, 48
  store i1 %t10853, ptr %v10854
  br i1 %t10853, label %rhs10855, label %done10856
rhs10855:
  %t10857 = load i64, ptr %v10850
  %t10858 = icmp sle i64 %t10857, 57
  store i1 %t10858, ptr %v10854
  br label %done10856
done10856:
  %t10859 = load i1, ptr %v10854
  store i1 %t10859, ptr %v10860
  br i1 %t10859, label %done10862, label %rhs10861
rhs10861:
  %t10863 = load i64, ptr %v10850
  %t10864 = icmp sge i64 %t10863, 65
  store i1 %t10864, ptr %v10865
  br i1 %t10864, label %rhs10866, label %done10867
rhs10866:
  %t10868 = load i64, ptr %v10850
  %t10869 = icmp sle i64 %t10868, 90
  store i1 %t10869, ptr %v10865
  br label %done10867
done10867:
  %t10870 = load i1, ptr %v10865
  store i1 %t10870, ptr %v10860
  br label %done10862
done10862:
  %t10871 = load i1, ptr %v10860
  store i1 %t10871, ptr %v10872
  br i1 %t10871, label %done10874, label %rhs10873
rhs10873:
  %t10875 = load i64, ptr %v10850
  %t10876 = icmp sge i64 %t10875, 97
  store i1 %t10876, ptr %v10877
  br i1 %t10876, label %rhs10878, label %done10879
rhs10878:
  %t10880 = load i64, ptr %v10850
  %t10881 = icmp sle i64 %t10880, 122
  store i1 %t10881, ptr %v10877
  br label %done10879
done10879:
  %t10882 = load i1, ptr %v10877
  store i1 %t10882, ptr %v10872
  br label %done10874
done10874:
  %t10883 = load i1, ptr %v10872
  store i1 %t10883, ptr %v10884
  br i1 %t10883, label %done10886, label %rhs10885
rhs10885:
  %t10887 = load i64, ptr %v10850
  %t10888 = icmp eq i64 %t10887, 45
  store i1 %t10888, ptr %v10884
  br label %done10886
done10886:
  %t10889 = load i1, ptr %v10884
  store i1 %t10889, ptr %v10890
  br i1 %t10889, label %done10892, label %rhs10891
rhs10891:
  %t10893 = load i64, ptr %v10850
  %t10894 = icmp eq i64 %t10893, 95
  store i1 %t10894, ptr %v10890
  br label %done10892
done10892:
  %t10895 = load i1, ptr %v10890
  store i1 %t10895, ptr %v10896
  br i1 %t10895, label %done10898, label %rhs10897
rhs10897:
  %t10899 = load i64, ptr %v10850
  %t10900 = icmp eq i64 %t10899, 46
  store i1 %t10900, ptr %v10896
  br label %done10898
done10898:
  %t10901 = load i1, ptr %v10896
  store i1 %t10901, ptr %v10902
  br i1 %t10901, label %done10904, label %rhs10903
rhs10903:
  %t10905 = load i64, ptr %v10850
  %t10906 = icmp eq i64 %t10905, 126
  store i1 %t10906, ptr %v10902
  br label %done10904
done10904:
  %t10907 = load i1, ptr %v10902
  br i1 %t10907, label %then10908, label %else10909
then10908:
  %t10910 = load i64, ptr %v10850
  %t10911 = trunc i64 %t10910 to i32
  %t10912 = call ptr @nv_chr_str(i32 %t10911)
  store ptr %t10912, ptr %v10913
  call void @__niv_push(ptr %v10836, ptr %v10913, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10851
else10909:
  %t10914 = load i64, ptr %v10850
  %t10915 = call ptr @"nv.u_hex2"(i64 %t10914)
  %t10916 = call ptr @__niv_cat(ptr @.s270, ptr %t10915)
  store ptr %t10916, ptr %v10917
  call void @__niv_push(ptr %v10836, ptr %v10917, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif10851
endif10851:
  br label %fstep10844
fstep10844:
  %t10918 = load i64, ptr %v10841
  %t10919 = add i64 %t10918, 1
  store i64 %t10919, ptr %v10841
  br label %fhead10842
fdone10845:
  %t10920 = load %List, ptr %v10836
  %t10921 = call ptr @"join.String"(%List %t10920, ptr @.s2)
  ret ptr %t10921
}
define { i8, ptr, ptr } @"nv.url_decode"(ptr %a0) {
entry:
  %v10922 = alloca ptr
  %v10925 = alloca %List
  %v10926 = alloca %List
  %v10927 = alloca i64
  %v10948 = alloca i64
  %v10950 = alloca i64
  %v10999 = alloca i1
  %v11026 = alloca i64
  %v11045 = alloca i64
  %v11054 = alloca i64
  %v11063 = alloca { i8, ptr }
  store ptr %a0, ptr %v10922
  br label %start
start:
  %t10923 = load ptr, ptr %v10922
  %t10924 = call %List @"nv.h_bytes"(ptr %t10923)
  store %List %t10924, ptr %v10925
  store %List zeroinitializer, ptr %v10926
  store i64 0, ptr %v10927
  br label %head10928
head10928:
  %t10931 = load i64, ptr %v10927
  %t10932 = load %List, ptr %v10925
  %t10933 = extractvalue %List %t10932, 0
  %t10934 = icmp slt i64 %t10931, %t10933
  br i1 %t10934, label %body10929, label %done10930
body10929:
  %t10936 = load i64, ptr %v10927
  %t10937 = getelementptr %List, ptr %v10925, i32 0, i32 0
  %t10938 = load i64, ptr %t10937
  %t10939 = call i64 @__niv_idx(i64 %t10938, i64 %t10936, ptr @.s271)
  %t10940 = getelementptr %List, ptr %v10925, i32 0, i32 2
  %t10941 = load ptr, ptr %t10940
  %t10942 = getelementptr i64, ptr %t10941, i64 %t10939
  %t10943 = load i64, ptr %t10942
  %t10944 = icmp eq i64 %t10943, 37
  br i1 %t10944, label %then10945, label %else10946
then10945:
  %t10947 = sub i64 0, 1
  store i64 %t10947, ptr %v10948
  %t10949 = sub i64 0, 1
  store i64 %t10949, ptr %v10950
  %t10952 = load i64, ptr %v10927
  %t10954 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10952, i64 2)
  %t10953 = extractvalue { i64, i1 } %t10954, 0
  %t10955 = extractvalue { i64, i1 } %t10954, 1
  br i1 %t10955, label %szbad10956, label %szok10957
szbad10956:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10957:
  %t10958 = load %List, ptr %v10925
  %t10959 = extractvalue %List %t10958, 0
  %t10961 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t10959, i64 1)
  %t10960 = extractvalue { i64, i1 } %t10961, 0
  %t10962 = extractvalue { i64, i1 } %t10961, 1
  br i1 %t10962, label %szbad10963, label %szok10964
szbad10963:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok10964:
  %t10965 = icmp sle i64 %t10953, %t10960
  br i1 %t10965, label %then10966, label %else10967
then10966:
  %t10968 = load i64, ptr %v10927
  %t10970 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10968, i64 1)
  %t10969 = extractvalue { i64, i1 } %t10970, 0
  %t10971 = extractvalue { i64, i1 } %t10970, 1
  br i1 %t10971, label %szbad10972, label %szok10973
szbad10972:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10973:
  %t10974 = getelementptr %List, ptr %v10925, i32 0, i32 0
  %t10975 = load i64, ptr %t10974
  %t10976 = call i64 @__niv_idx(i64 %t10975, i64 %t10969, ptr @.s271)
  %t10977 = getelementptr %List, ptr %v10925, i32 0, i32 2
  %t10978 = load ptr, ptr %t10977
  %t10979 = getelementptr i64, ptr %t10978, i64 %t10976
  %t10980 = load i64, ptr %t10979
  %t10981 = call i64 @"nv.jp_hex"(i64 %t10980)
  store i64 %t10981, ptr %v10948
  %t10982 = load i64, ptr %v10927
  %t10984 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t10982, i64 2)
  %t10983 = extractvalue { i64, i1 } %t10984, 0
  %t10985 = extractvalue { i64, i1 } %t10984, 1
  br i1 %t10985, label %szbad10986, label %szok10987
szbad10986:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok10987:
  %t10988 = getelementptr %List, ptr %v10925, i32 0, i32 0
  %t10989 = load i64, ptr %t10988
  %t10990 = call i64 @__niv_idx(i64 %t10989, i64 %t10983, ptr @.s271)
  %t10991 = getelementptr %List, ptr %v10925, i32 0, i32 2
  %t10992 = load ptr, ptr %t10991
  %t10993 = getelementptr i64, ptr %t10992, i64 %t10990
  %t10994 = load i64, ptr %t10993
  %t10995 = call i64 @"nv.jp_hex"(i64 %t10994)
  store i64 %t10995, ptr %v10950
  br label %endif10951
else10967:
  br label %endif10951
endif10951:
  %t10997 = load i64, ptr %v10948
  %t10998 = icmp slt i64 %t10997, 0
  store i1 %t10998, ptr %v10999
  br i1 %t10998, label %done11001, label %rhs11000
rhs11000:
  %t11002 = load i64, ptr %v10950
  %t11003 = icmp slt i64 %t11002, 0
  store i1 %t11003, ptr %v10999
  br label %done11001
done11001:
  %t11004 = load i1, ptr %v10999
  br i1 %t11004, label %then11005, label %else11006
then11005:
  %t11007 = load i64, ptr %v10927
  %t11008 = call ptr @__niv_int_str(i64 %t11007)
  %t11009 = call ptr @__niv_cat(ptr @.s272, ptr %t11008)
  %t11010 = call ptr @__niv_cat(ptr %t11009, ptr @.s273)
  %t11011 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11012 = insertvalue { i8, ptr, ptr } %t11011, ptr @.s2, 1
  %t11013 = insertvalue { i8, ptr, ptr } %t11012, ptr %t11010, 2
  ret { i8, ptr, ptr } %t11013
else11006:
  br label %endif10996
endif10996:
  %t11014 = load i64, ptr %v10948
  %t11016 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t11014, i64 16)
  %t11015 = extractvalue { i64, i1 } %t11016, 0
  %t11017 = extractvalue { i64, i1 } %t11016, 1
  br i1 %t11017, label %szbad11018, label %szok11019
szbad11018:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok11019:
  %t11020 = load i64, ptr %v10950
  %t11022 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11015, i64 %t11020)
  %t11021 = extractvalue { i64, i1 } %t11022, 0
  %t11023 = extractvalue { i64, i1 } %t11022, 1
  br i1 %t11023, label %szbad11024, label %szok11025
szbad11024:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11025:
  store i64 %t11021, ptr %v11026
  call void @__niv_push(ptr %v10926, ptr %v11026, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  %t11027 = load i64, ptr %v10927
  %t11029 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11027, i64 3)
  %t11028 = extractvalue { i64, i1 } %t11029, 0
  %t11030 = extractvalue { i64, i1 } %t11029, 1
  br i1 %t11030, label %szbad11031, label %szok11032
szbad11031:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11032:
  store i64 %t11028, ptr %v10927
  br label %head10928
else10946:
  br label %endif10935
endif10935:
  %t11034 = load i64, ptr %v10927
  %t11035 = getelementptr %List, ptr %v10925, i32 0, i32 0
  %t11036 = load i64, ptr %t11035
  %t11037 = call i64 @__niv_idx(i64 %t11036, i64 %t11034, ptr @.s271)
  %t11038 = getelementptr %List, ptr %v10925, i32 0, i32 2
  %t11039 = load ptr, ptr %t11038
  %t11040 = getelementptr i64, ptr %t11039, i64 %t11037
  %t11041 = load i64, ptr %t11040
  %t11042 = icmp eq i64 %t11041, 43
  br i1 %t11042, label %then11043, label %else11044
then11043:
  store i64 32, ptr %v11045
  call void @__niv_push(ptr %v10926, ptr %v11045, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif11033
else11044:
  %t11046 = load i64, ptr %v10927
  %t11047 = getelementptr %List, ptr %v10925, i32 0, i32 0
  %t11048 = load i64, ptr %t11047
  %t11049 = call i64 @__niv_idx(i64 %t11048, i64 %t11046, ptr @.s271)
  %t11050 = getelementptr %List, ptr %v10925, i32 0, i32 2
  %t11051 = load ptr, ptr %t11050
  %t11052 = getelementptr i64, ptr %t11051, i64 %t11049
  %t11053 = load i64, ptr %t11052
  store i64 %t11053, ptr %v11054
  call void @__niv_push(ptr %v10926, ptr %v11054, i64 ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64))
  br label %endif11033
endif11033:
  %t11055 = load i64, ptr %v10927
  %t11057 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11055, i64 1)
  %t11056 = extractvalue { i64, i1 } %t11057, 0
  %t11058 = extractvalue { i64, i1 } %t11057, 1
  br i1 %t11058, label %szbad11059, label %szok11060
szbad11059:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11060:
  store i64 %t11056, ptr %v10927
  br label %head10928
done10930:
  %t11061 = load %List, ptr %v10926
  %t11062 = call { i8, ptr } @"nv.h_utf8"(%List %t11061)
  store { i8, ptr } %t11062, ptr %v11063
  %t11065 = load { i8, ptr }, ptr %v11063
  %t11066 = extractvalue { i8, ptr } %t11065, 0
  %t11067 = icmp ne i8 %t11066, 0
  %t11068 = xor i1 %t11067, true
  br i1 %t11068, label %then11069, label %else11070
then11069:
  %t11071 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11072 = insertvalue { i8, ptr, ptr } %t11071, ptr @.s2, 1
  %t11073 = insertvalue { i8, ptr, ptr } %t11072, ptr @.s241, 2
  ret { i8, ptr, ptr } %t11073
else11070:
  br label %endif11064
endif11064:
  %t11074 = load { i8, ptr }, ptr %v11063
  %t11075 = extractvalue { i8, ptr } %t11074, 0
  %t11076 = icmp ne i8 %t11075, 0
  br i1 %t11076, label %unwok11077, label %unwbad11078
unwbad11078:
  call void @__niv_crash(ptr @.s60)
  unreachable
unwok11077:
  %t11079 = extractvalue { i8, ptr } %t11074, 1
  %t11080 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11081 = insertvalue { i8, ptr, ptr } %t11080, ptr %t11079, 1
  %t11082 = insertvalue { i8, ptr, ptr } %t11081, ptr null, 2
  ret { i8, ptr, ptr } %t11082
}
define { %List, %List } @"nv.url_query"(ptr %a0) {
entry:
  %v11083 = alloca ptr
  %v11085 = alloca ptr
  %v11088 = alloca i64
  %v11106 = alloca i64
  %v11115 = alloca { %List, %List }
  %v11117 = alloca { %List, %List }
  %v11119 = alloca %List
  %v11123 = alloca i64
  %v11132 = alloca ptr
  %v11140 = alloca ptr
  %v11141 = alloca ptr
  %v11144 = alloca i64
  %v11165 = alloca { i8, ptr, ptr }
  %v11168 = alloca { i8, ptr, ptr }
  store ptr %a0, ptr %v11083
  br label %start
start:
  %t11084 = load ptr, ptr %v11083
  store ptr %t11084, ptr %v11085
  %t11086 = load ptr, ptr %v11083
  %t11087 = call i64 @nv_find(ptr %t11086, ptr @.s274)
  store i64 %t11087, ptr %v11088
  %t11090 = load i64, ptr %v11088
  %t11091 = icmp sge i64 %t11090, 0
  br i1 %t11091, label %then11092, label %else11093
then11092:
  %t11094 = load ptr, ptr %v11083
  %t11095 = load i64, ptr %v11088
  %t11097 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11095, i64 1)
  %t11096 = extractvalue { i64, i1 } %t11097, 0
  %t11098 = extractvalue { i64, i1 } %t11097, 1
  br i1 %t11098, label %szbad11099, label %szok11100
szbad11099:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11100:
  %t11101 = load ptr, ptr %v11083
  %t11102 = call i64 @__niv_ulen(ptr %t11101)
  %t11103 = call ptr @nv_slice(ptr %t11094, i64 %t11096, i64 %t11102)
  store ptr %t11103, ptr %v11085
  br label %endif11089
else11093:
  br label %endif11089
endif11089:
  %t11104 = load ptr, ptr %v11085
  %t11105 = call i64 @nv_find(ptr %t11104, ptr @.s275)
  store i64 %t11105, ptr %v11106
  %t11108 = load i64, ptr %v11106
  %t11109 = icmp sge i64 %t11108, 0
  br i1 %t11109, label %then11110, label %else11111
then11110:
  %t11112 = load ptr, ptr %v11085
  %t11113 = load i64, ptr %v11106
  %t11114 = call ptr @nv_slice(ptr %t11112, i64 0, i64 %t11113)
  store ptr %t11114, ptr %v11085
  br label %endif11107
else11111:
  br label %endif11107
endif11107:
  store { %List, %List } zeroinitializer, ptr %v11115
  %t11116 = load { %List, %List }, ptr %v11115
  store { %List, %List } %t11116, ptr %v11117
  %t11118 = load ptr, ptr %v11085
  call void @nv_split(ptr %v11119, ptr %t11118, ptr @.s276)
  %t11120 = load %List, ptr %v11119
  %t11121 = extractvalue %List %t11120, 0
  %t11122 = extractvalue %List %t11120, 2
  store i64 0, ptr %v11123
  br label %fhead11124
fhead11124:
  %t11128 = load i64, ptr %v11123
  %t11129 = icmp slt i64 %t11128, %t11121
  br i1 %t11129, label %fbody11125, label %fdone11127
fbody11125:
  %t11130 = getelementptr ptr, ptr %t11122, i64 %t11128
  %t11131 = load ptr, ptr %t11130
  store ptr %t11131, ptr %v11132
  %t11134 = load ptr, ptr %v11132
  %t11136 = call i32 @strcmp(ptr %t11134, ptr @.s2)
  %t11135 = icmp eq i32 %t11136, 0
  br i1 %t11135, label %then11137, label %else11138
then11137:
  br label %fstep11126
else11138:
  br label %endif11133
endif11133:
  %t11139 = load ptr, ptr %v11132
  store ptr %t11139, ptr %v11140
  store ptr @.s2, ptr %v11141
  %t11142 = load ptr, ptr %v11132
  %t11143 = call i64 @nv_find(ptr %t11142, ptr @.s239)
  store i64 %t11143, ptr %v11144
  %t11146 = load i64, ptr %v11144
  %t11147 = icmp sge i64 %t11146, 0
  br i1 %t11147, label %then11148, label %else11149
then11148:
  %t11150 = load ptr, ptr %v11132
  %t11151 = load i64, ptr %v11144
  %t11152 = call ptr @nv_slice(ptr %t11150, i64 0, i64 %t11151)
  store ptr %t11152, ptr %v11140
  %t11153 = load ptr, ptr %v11132
  %t11154 = load i64, ptr %v11144
  %t11156 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11154, i64 1)
  %t11155 = extractvalue { i64, i1 } %t11156, 0
  %t11157 = extractvalue { i64, i1 } %t11156, 1
  br i1 %t11157, label %szbad11158, label %szok11159
szbad11158:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11159:
  %t11160 = load ptr, ptr %v11132
  %t11161 = call i64 @__niv_ulen(ptr %t11160)
  %t11162 = call ptr @nv_slice(ptr %t11153, i64 %t11155, i64 %t11161)
  store ptr %t11162, ptr %v11141
  br label %endif11145
else11149:
  br label %endif11145
endif11145:
  %t11163 = load ptr, ptr %v11140
  %t11164 = call { i8, ptr, ptr } @"nv.url_decode"(ptr %t11163)
  store { i8, ptr, ptr } %t11164, ptr %v11165
  %t11166 = load ptr, ptr %v11141
  %t11167 = call { i8, ptr, ptr } @"nv.url_decode"(ptr %t11166)
  store { i8, ptr, ptr } %t11167, ptr %v11168
  %t11169 = load { i8, ptr, ptr }, ptr %v11168
  %t11170 = extractvalue { i8, ptr, ptr } %t11169, 0
  %t11171 = icmp ne i8 %t11170, 0
  %t11172 = load ptr, ptr %v11141
  %t11173 = extractvalue { i8, ptr, ptr } %t11169, 1
  %t11174 = select i1 %t11171, ptr %t11173, ptr %t11172
  %t11175 = load { i8, ptr, ptr }, ptr %v11165
  %t11176 = extractvalue { i8, ptr, ptr } %t11175, 0
  %t11177 = icmp ne i8 %t11176, 0
  %t11178 = load ptr, ptr %v11140
  %t11179 = extractvalue { i8, ptr, ptr } %t11175, 1
  %t11180 = select i1 %t11177, ptr %t11179, ptr %t11178
  %t11186 = call ptr @"mslot.String.String"(ptr %v11117, ptr %t11180, ptr @.s230, i1 true)
  store ptr %t11174, ptr %t11186
  br label %fstep11126
fstep11126:
  %t11187 = load i64, ptr %v11123
  %t11188 = add i64 %t11187, 1
  store i64 %t11188, ptr %v11123
  br label %fhead11124
fdone11127:
  %t11189 = load { %List, %List }, ptr %v11117
  %t11190 = call { %List, %List } @"clone.Map_of_String_to_String"({ %List, %List } %t11189)
  ret { %List, %List } %t11190
}
define { i8, { %List, %List }, ptr } @"nv.url_parts"(ptr %a0) {
entry:
  %v11191 = alloca ptr
  %v11194 = alloca ptr
  %v11197 = alloca i64
  %v11212 = alloca ptr
  %v11223 = alloca ptr
  %v11224 = alloca ptr
  %v11227 = alloca i64
  %v11246 = alloca ptr
  %v11249 = alloca i64
  %v11269 = alloca ptr
  %v11270 = alloca ptr
  %v11273 = alloca i64
  %v11288 = alloca %List
  %v11290 = alloca %List
  %v11292 = alloca i64
  %v11295 = alloca i64
  %v11296 = alloca i64
  %v11336 = alloca ptr
  %v11337 = alloca ptr
  %v11351 = alloca %List
  %v11353 = alloca %List
  %v11355 = alloca i64
  %v11358 = alloca i64
  %v11359 = alloca i64
  %v11398 = alloca ptr
  %v11402 = alloca i1
  %v11404 = alloca %List
  %v11408 = alloca i64
  %v11417 = alloca i32
  %v11422 = alloca i1
  %v11453 = alloca { %List, %List }
  %v11455 = alloca { %List, %List }
  store ptr %a0, ptr %v11191
  br label %start
start:
  %t11192 = load ptr, ptr %v11191
  %t11193 = call ptr @nv_trim_x(ptr %t11192, i32 1, i32 1)
  store ptr %t11193, ptr %v11194
  %t11195 = load ptr, ptr %v11194
  %t11196 = call i64 @nv_find(ptr %t11195, ptr @.s278)
  store i64 %t11196, ptr %v11197
  %t11199 = load i64, ptr %v11197
  %t11200 = icmp slt i64 %t11199, 0
  br i1 %t11200, label %then11201, label %else11202
then11201:
  %t11203 = load ptr, ptr %v11191
  %t11204 = call ptr @__niv_cat(ptr @.s63, ptr %t11203)
  %t11205 = call ptr @__niv_cat(ptr %t11204, ptr @.s279)
  %t11206 = insertvalue { i8, { %List, %List }, ptr } undef, i8 0, 0
  %t11207 = insertvalue { i8, { %List, %List }, ptr } %t11206, { %List, %List } zeroinitializer, 1
  %t11208 = insertvalue { i8, { %List, %List }, ptr } %t11207, ptr %t11205, 2
  ret { i8, { %List, %List }, ptr } %t11208
else11202:
  br label %endif11198
endif11198:
  %t11209 = load ptr, ptr %v11194
  %t11210 = load i64, ptr %v11197
  %t11211 = call ptr @nv_slice(ptr %t11209, i64 0, i64 %t11210)
  store ptr %t11211, ptr %v11212
  %t11213 = load ptr, ptr %v11194
  %t11214 = load i64, ptr %v11197
  %t11216 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11214, i64 3)
  %t11215 = extractvalue { i64, i1 } %t11216, 0
  %t11217 = extractvalue { i64, i1 } %t11216, 1
  br i1 %t11217, label %szbad11218, label %szok11219
szbad11218:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11219:
  %t11220 = load ptr, ptr %v11194
  %t11221 = call i64 @__niv_ulen(ptr %t11220)
  %t11222 = call ptr @nv_slice(ptr %t11213, i64 %t11215, i64 %t11221)
  store ptr %t11222, ptr %v11223
  store ptr @.s2, ptr %v11224
  %t11225 = load ptr, ptr %v11223
  %t11226 = call i64 @nv_find(ptr %t11225, ptr @.s275)
  store i64 %t11226, ptr %v11227
  %t11229 = load i64, ptr %v11227
  %t11230 = icmp sge i64 %t11229, 0
  br i1 %t11230, label %then11231, label %else11232
then11231:
  %t11233 = load ptr, ptr %v11223
  %t11234 = load i64, ptr %v11227
  %t11236 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11234, i64 1)
  %t11235 = extractvalue { i64, i1 } %t11236, 0
  %t11237 = extractvalue { i64, i1 } %t11236, 1
  br i1 %t11237, label %szbad11238, label %szok11239
szbad11238:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11239:
  %t11240 = load ptr, ptr %v11223
  %t11241 = call i64 @__niv_ulen(ptr %t11240)
  %t11242 = call ptr @nv_slice(ptr %t11233, i64 %t11235, i64 %t11241)
  store ptr %t11242, ptr %v11224
  %t11243 = load ptr, ptr %v11223
  %t11244 = load i64, ptr %v11227
  %t11245 = call ptr @nv_slice(ptr %t11243, i64 0, i64 %t11244)
  store ptr %t11245, ptr %v11223
  br label %endif11228
else11232:
  br label %endif11228
endif11228:
  store ptr @.s2, ptr %v11246
  %t11247 = load ptr, ptr %v11223
  %t11248 = call i64 @nv_find(ptr %t11247, ptr @.s274)
  store i64 %t11248, ptr %v11249
  %t11251 = load i64, ptr %v11249
  %t11252 = icmp sge i64 %t11251, 0
  br i1 %t11252, label %then11253, label %else11254
then11253:
  %t11255 = load ptr, ptr %v11223
  %t11256 = load i64, ptr %v11249
  %t11258 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11256, i64 1)
  %t11257 = extractvalue { i64, i1 } %t11258, 0
  %t11259 = extractvalue { i64, i1 } %t11258, 1
  br i1 %t11259, label %szbad11260, label %szok11261
szbad11260:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11261:
  %t11262 = load ptr, ptr %v11223
  %t11263 = call i64 @__niv_ulen(ptr %t11262)
  %t11264 = call ptr @nv_slice(ptr %t11255, i64 %t11257, i64 %t11263)
  store ptr %t11264, ptr %v11246
  %t11265 = load ptr, ptr %v11223
  %t11266 = load i64, ptr %v11249
  %t11267 = call ptr @nv_slice(ptr %t11265, i64 0, i64 %t11266)
  store ptr %t11267, ptr %v11223
  br label %endif11250
else11254:
  br label %endif11250
endif11250:
  %t11268 = load ptr, ptr %v11223
  store ptr %t11268, ptr %v11269
  store ptr @.s3, ptr %v11270
  %t11271 = load ptr, ptr %v11223
  %t11272 = call i64 @nv_find(ptr %t11271, ptr @.s3)
  store i64 %t11272, ptr %v11273
  %t11275 = load i64, ptr %v11273
  %t11276 = icmp sge i64 %t11275, 0
  br i1 %t11276, label %then11277, label %else11278
then11277:
  %t11279 = load ptr, ptr %v11223
  %t11280 = load i64, ptr %v11273
  %t11281 = call ptr @nv_slice(ptr %t11279, i64 0, i64 %t11280)
  store ptr %t11281, ptr %v11269
  %t11282 = load ptr, ptr %v11223
  %t11283 = load i64, ptr %v11273
  %t11284 = load ptr, ptr %v11223
  %t11285 = call i64 @__niv_ulen(ptr %t11284)
  %t11286 = call ptr @nv_slice(ptr %t11282, i64 %t11283, i64 %t11285)
  store ptr %t11286, ptr %v11270
  br label %endif11274
else11278:
  br label %endif11274
endif11274:
  %t11287 = load ptr, ptr %v11269
  call void @nv_chars(ptr %v11288, ptr %t11287)
  %t11289 = load %List, ptr %v11288
  store %List %t11289, ptr %v11290
  %t11291 = sub i64 0, 1
  store i64 %t11291, ptr %v11292
  %t11293 = load %List, ptr %v11290
  %t11294 = extractvalue %List %t11293, 0
  store i64 0, ptr %v11295
  store i64 %t11294, ptr %v11296
  br label %chead11297
chead11297:
  %t11301 = load i64, ptr %v11295
  %t11302 = load i64, ptr %v11296
  %t11303 = icmp slt i64 %t11301, %t11302
  br i1 %t11303, label %cbody11298, label %cdone11300
cbody11298:
  %t11305 = load i64, ptr %v11295
  %t11306 = getelementptr %List, ptr %v11290, i32 0, i32 0
  %t11307 = load i64, ptr %t11306
  %t11308 = call i64 @__niv_idx(i64 %t11307, i64 %t11305, ptr @.s4)
  %t11309 = getelementptr %List, ptr %v11290, i32 0, i32 2
  %t11310 = load ptr, ptr %t11309
  %t11311 = getelementptr i32, ptr %t11310, i64 %t11308
  %t11312 = load i32, ptr %t11311
  %t11313 = zext i32 %t11312 to i64
  %t11314 = icmp eq i64 %t11313, 64
  br i1 %t11314, label %then11315, label %else11316
then11315:
  %t11317 = load i64, ptr %v11295
  store i64 %t11317, ptr %v11292
  br label %endif11304
else11316:
  br label %endif11304
endif11304:
  br label %cstep11299
cstep11299:
  %t11318 = load i64, ptr %v11295
  %t11319 = add i64 %t11318, 1
  store i64 %t11319, ptr %v11295
  br label %chead11297
cdone11300:
  %t11321 = load i64, ptr %v11292
  %t11322 = icmp sge i64 %t11321, 0
  br i1 %t11322, label %then11323, label %else11324
then11323:
  %t11325 = load ptr, ptr %v11269
  %t11326 = load i64, ptr %v11292
  %t11328 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11326, i64 1)
  %t11327 = extractvalue { i64, i1 } %t11328, 0
  %t11329 = extractvalue { i64, i1 } %t11328, 1
  br i1 %t11329, label %szbad11330, label %szok11331
szbad11330:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11331:
  %t11332 = load ptr, ptr %v11269
  %t11333 = call i64 @__niv_ulen(ptr %t11332)
  %t11334 = call ptr @nv_slice(ptr %t11325, i64 %t11327, i64 %t11333)
  store ptr %t11334, ptr %v11269
  br label %endif11320
else11324:
  br label %endif11320
endif11320:
  %t11335 = load ptr, ptr %v11269
  store ptr %t11335, ptr %v11336
  store ptr @.s2, ptr %v11337
  %t11339 = load ptr, ptr %v11212
  %t11341 = call i32 @strcmp(ptr %t11339, ptr @.s280)
  %t11340 = icmp eq i32 %t11341, 0
  br i1 %t11340, label %then11342, label %else11343
then11342:
  store ptr @.s281, ptr %v11337
  br label %endif11338
else11343:
  br label %endif11338
endif11338:
  %t11345 = load ptr, ptr %v11212
  %t11347 = call i32 @strcmp(ptr %t11345, ptr @.s282)
  %t11346 = icmp eq i32 %t11347, 0
  br i1 %t11346, label %then11348, label %else11349
then11348:
  store ptr @.s283, ptr %v11337
  br label %endif11344
else11349:
  br label %endif11344
endif11344:
  %t11350 = load ptr, ptr %v11269
  call void @nv_chars(ptr %v11351, ptr %t11350)
  %t11352 = load %List, ptr %v11351
  store %List %t11352, ptr %v11353
  %t11354 = sub i64 0, 1
  store i64 %t11354, ptr %v11355
  %t11356 = load %List, ptr %v11353
  %t11357 = extractvalue %List %t11356, 0
  store i64 0, ptr %v11358
  store i64 %t11357, ptr %v11359
  br label %chead11360
chead11360:
  %t11364 = load i64, ptr %v11358
  %t11365 = load i64, ptr %v11359
  %t11366 = icmp slt i64 %t11364, %t11365
  br i1 %t11366, label %cbody11361, label %cdone11363
cbody11361:
  %t11368 = load i64, ptr %v11358
  %t11369 = getelementptr %List, ptr %v11353, i32 0, i32 0
  %t11370 = load i64, ptr %t11369
  %t11371 = call i64 @__niv_idx(i64 %t11370, i64 %t11368, ptr @.s284)
  %t11372 = getelementptr %List, ptr %v11353, i32 0, i32 2
  %t11373 = load ptr, ptr %t11372
  %t11374 = getelementptr i32, ptr %t11373, i64 %t11371
  %t11375 = load i32, ptr %t11374
  %t11376 = zext i32 %t11375 to i64
  %t11377 = icmp eq i64 %t11376, 58
  br i1 %t11377, label %then11378, label %else11379
then11378:
  %t11380 = load i64, ptr %v11358
  store i64 %t11380, ptr %v11355
  br label %endif11367
else11379:
  br label %endif11367
endif11367:
  br label %cstep11362
cstep11362:
  %t11381 = load i64, ptr %v11358
  %t11382 = add i64 %t11381, 1
  store i64 %t11382, ptr %v11358
  br label %chead11360
cdone11363:
  %t11384 = load i64, ptr %v11355
  %t11385 = icmp sge i64 %t11384, 0
  br i1 %t11385, label %then11386, label %else11387
then11386:
  %t11388 = load ptr, ptr %v11269
  %t11389 = load i64, ptr %v11355
  %t11391 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11389, i64 1)
  %t11390 = extractvalue { i64, i1 } %t11391, 0
  %t11392 = extractvalue { i64, i1 } %t11391, 1
  br i1 %t11392, label %szbad11393, label %szok11394
szbad11393:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11394:
  %t11395 = load ptr, ptr %v11269
  %t11396 = call i64 @__niv_ulen(ptr %t11395)
  %t11397 = call ptr @nv_slice(ptr %t11388, i64 %t11390, i64 %t11396)
  store ptr %t11397, ptr %v11398
  %t11399 = load ptr, ptr %v11398
  %t11400 = call i64 @__niv_ulen(ptr %t11399)
  %t11401 = icmp sgt i64 %t11400, 0
  store i1 %t11401, ptr %v11402
  %t11403 = load ptr, ptr %v11398
  call void @nv_chars(ptr %v11404, ptr %t11403)
  %t11405 = load %List, ptr %v11404
  %t11406 = extractvalue %List %t11405, 0
  %t11407 = extractvalue %List %t11405, 2
  store i64 0, ptr %v11408
  br label %fhead11409
fhead11409:
  %t11413 = load i64, ptr %v11408
  %t11414 = icmp slt i64 %t11413, %t11406
  br i1 %t11414, label %fbody11410, label %fdone11412
fbody11410:
  %t11415 = getelementptr i32, ptr %t11407, i64 %t11413
  %t11416 = load i32, ptr %t11415
  store i32 %t11416, ptr %v11417
  %t11419 = load i32, ptr %v11417
  %t11420 = zext i32 %t11419 to i64
  %t11421 = icmp slt i64 %t11420, 48
  store i1 %t11421, ptr %v11422
  br i1 %t11421, label %done11424, label %rhs11423
rhs11423:
  %t11425 = load i32, ptr %v11417
  %t11426 = zext i32 %t11425 to i64
  %t11427 = icmp sgt i64 %t11426, 57
  store i1 %t11427, ptr %v11422
  br label %done11424
done11424:
  %t11428 = load i1, ptr %v11422
  br i1 %t11428, label %then11429, label %else11430
then11429:
  store i1 false, ptr %v11402
  br label %endif11418
else11430:
  br label %endif11418
endif11418:
  br label %fstep11411
fstep11411:
  %t11431 = load i64, ptr %v11408
  %t11432 = add i64 %t11431, 1
  store i64 %t11432, ptr %v11408
  br label %fhead11409
fdone11412:
  %t11434 = load i1, ptr %v11402
  br i1 %t11434, label %then11435, label %else11436
then11435:
  %t11437 = load ptr, ptr %v11269
  %t11438 = load i64, ptr %v11355
  %t11439 = call ptr @nv_slice(ptr %t11437, i64 0, i64 %t11438)
  store ptr %t11439, ptr %v11336
  %t11440 = load ptr, ptr %v11398
  store ptr %t11440, ptr %v11337
  br label %endif11433
else11436:
  br label %endif11433
endif11433:
  br label %endif11383
else11387:
  br label %endif11383
endif11383:
  %t11442 = load ptr, ptr %v11336
  %t11444 = call i32 @strcmp(ptr %t11442, ptr @.s2)
  %t11443 = icmp eq i32 %t11444, 0
  br i1 %t11443, label %then11445, label %else11446
then11445:
  %t11447 = load ptr, ptr %v11191
  %t11448 = call ptr @__niv_cat(ptr @.s63, ptr %t11447)
  %t11449 = call ptr @__niv_cat(ptr %t11448, ptr @.s285)
  %t11450 = insertvalue { i8, { %List, %List }, ptr } undef, i8 0, 0
  %t11451 = insertvalue { i8, { %List, %List }, ptr } %t11450, { %List, %List } zeroinitializer, 1
  %t11452 = insertvalue { i8, { %List, %List }, ptr } %t11451, ptr %t11449, 2
  ret { i8, { %List, %List }, ptr } %t11452
else11446:
  br label %endif11441
endif11441:
  store { %List, %List } zeroinitializer, ptr %v11453
  %t11454 = load { %List, %List }, ptr %v11453
  store { %List, %List } %t11454, ptr %v11455
  %t11456 = load ptr, ptr %v11212
  %t11457 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s286, ptr @.s230, i1 true)
  store ptr %t11456, ptr %t11457
  %t11458 = load ptr, ptr %v11336
  %t11459 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s287, ptr @.s230, i1 true)
  store ptr %t11458, ptr %t11459
  %t11460 = load ptr, ptr %v11337
  %t11461 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s288, ptr @.s230, i1 true)
  store ptr %t11460, ptr %t11461
  %t11462 = load ptr, ptr %v11270
  %t11463 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s289, ptr @.s230, i1 true)
  store ptr %t11462, ptr %t11463
  %t11464 = load ptr, ptr %v11246
  %t11465 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s290, ptr @.s230, i1 true)
  store ptr %t11464, ptr %t11465
  %t11466 = load ptr, ptr %v11224
  %t11467 = call ptr @"mslot.String.String"(ptr %v11455, ptr @.s291, ptr @.s230, i1 true)
  store ptr %t11466, ptr %t11467
  %t11468 = load { %List, %List }, ptr %v11455
  %t11469 = call { %List, %List } @"clone.Map_of_String_to_String"({ %List, %List } %t11468)
  %t11470 = insertvalue { i8, { %List, %List }, ptr } undef, i8 1, 0
  %t11471 = insertvalue { i8, { %List, %List }, ptr } %t11470, { %List, %List } %t11469, 1
  %t11472 = insertvalue { i8, { %List, %List }, ptr } %t11471, ptr null, 2
  ret { i8, { %List, %List }, ptr } %t11472
}
define { i8, ptr, ptr } @"nv.http_request"(ptr %a0, ptr %a1, ptr %a2, i64 %a3, i64 %a4) {
entry:
  %v11473 = alloca ptr
  %v11474 = alloca ptr
  %v11475 = alloca ptr
  %v11476 = alloca i64
  %v11477 = alloca i64
  %v11480 = alloca { i8, { %List, %List }, ptr }
  %v11503 = alloca { %List, %List }
  %v11506 = alloca ptr
  %v11518 = alloca i64
  %v11554 = alloca ptr
  %v11576 = alloca i64
  %v11587 = alloca i64
  %v11591 = alloca i1
  %v11600 = alloca ptr
  %v11624 = alloca ptr
  %v11629 = alloca ptr
  %v11673 = alloca i1
  store ptr %a0, ptr %v11473
  store ptr %a1, ptr %v11474
  store ptr %a2, ptr %v11475
  store i64 %a3, ptr %v11476
  store i64 %a4, ptr %v11477
  br label %start
start:
  %t11478 = load ptr, ptr %v11474
  %t11479 = call { i8, { %List, %List }, ptr } @"nv.url_parts"(ptr %t11478)
  store { i8, { %List, %List }, ptr } %t11479, ptr %v11480
  %t11482 = load { i8, { %List, %List }, ptr }, ptr %v11480
  %t11483 = extractvalue { i8, { %List, %List }, ptr } %t11482, 0
  %t11484 = icmp ne i8 %t11483, 0
  %t11485 = xor i1 %t11484, true
  br i1 %t11485, label %then11486, label %else11487
then11486:
  %t11488 = load { i8, { %List, %List }, ptr }, ptr %v11480
  %t11489 = extractvalue { i8, { %List, %List }, ptr } %t11488, 0
  %t11490 = icmp ne i8 %t11489, 0
  %t11491 = extractvalue { i8, { %List, %List }, ptr } %t11488, 2
  %t11492 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11493 = insertvalue { i8, ptr, ptr } %t11492, ptr @.s2, 1
  %t11494 = insertvalue { i8, ptr, ptr } %t11493, ptr %t11491, 2
  ret { i8, ptr, ptr } %t11494
else11487:
  br label %endif11481
endif11481:
  %t11495 = load { i8, { %List, %List }, ptr }, ptr %v11480
  %t11496 = extractvalue { i8, { %List, %List }, ptr } %t11495, 0
  %t11497 = icmp ne i8 %t11496, 0
  br i1 %t11497, label %unwok11498, label %unwbad11499
unwbad11499:
  %t11500 = extractvalue { i8, { %List, %List }, ptr } %t11495, 2
  %t11501 = call ptr @__niv_cat(ptr @.s61, ptr %t11500)
  call void @__niv_crash(ptr %t11501)
  unreachable
unwok11498:
  %t11502 = extractvalue { i8, { %List, %List }, ptr } %t11495, 1
  store { %List, %List } %t11502, ptr %v11503
  %t11504 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s286, ptr @.s189, i1 false)
  %t11505 = load ptr, ptr %t11504
  store ptr %t11505, ptr %v11506
  %t11508 = load ptr, ptr %v11506
  %t11510 = call i32 @strcmp(ptr %t11508, ptr @.s280)
  %t11509 = icmp eq i32 %t11510, 0
  br i1 %t11509, label %then11511, label %else11512
then11511:
  %t11513 = load ptr, ptr %v11473
  %t11514 = load ptr, ptr %v11474
  %t11515 = load ptr, ptr %v11475
  %t11516 = load i64, ptr %v11476
  %t11517 = call i64 @nv_curl_f(ptr %t11513, ptr %t11514, ptr %t11515, i64 %t11516)
  store i64 %t11517, ptr %v11518
  %t11520 = load i64, ptr %v11518
  %t11521 = icmp eq i64 %t11520, 0
  br i1 %t11521, label %then11522, label %else11523
then11522:
  %t11524 = call ptr @nv_http_body()
  %t11525 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11526 = insertvalue { i8, ptr, ptr } %t11525, ptr %t11524, 1
  %t11527 = insertvalue { i8, ptr, ptr } %t11526, ptr null, 2
  ret { i8, ptr, ptr } %t11527
else11523:
  br label %endif11519
endif11519:
  %t11529 = load i64, ptr %v11518
  %t11530 = icmp eq i64 %t11529, 1
  br i1 %t11530, label %then11531, label %else11532
then11531:
  %t11533 = call ptr @nv_net_err()
  %t11534 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11535 = insertvalue { i8, ptr, ptr } %t11534, ptr @.s2, 1
  %t11536 = insertvalue { i8, ptr, ptr } %t11535, ptr %t11533, 2
  ret { i8, ptr, ptr } %t11536
else11532:
  br label %endif11528
endif11528:
  %t11537 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11538 = insertvalue { i8, ptr, ptr } %t11537, ptr @.s2, 1
  %t11539 = insertvalue { i8, ptr, ptr } %t11538, ptr @.s292, 2
  ret { i8, ptr, ptr } %t11539
else11512:
  br label %endif11507
endif11507:
  %t11541 = load ptr, ptr %v11506
  %t11543 = call i32 @strcmp(ptr %t11541, ptr @.s282)
  %t11542 = icmp ne i32 %t11543, 0
  br i1 %t11542, label %then11544, label %else11545
then11544:
  %t11546 = load ptr, ptr %v11506
  %t11547 = call ptr @__niv_cat(ptr @.s293, ptr %t11546)
  %t11548 = call ptr @__niv_cat(ptr %t11547, ptr @.s278)
  %t11549 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11550 = insertvalue { i8, ptr, ptr } %t11549, ptr @.s2, 1
  %t11551 = insertvalue { i8, ptr, ptr } %t11550, ptr %t11548, 2
  ret { i8, ptr, ptr } %t11551
else11545:
  br label %endif11540
endif11540:
  %t11552 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s289, ptr @.s189, i1 false)
  %t11553 = load ptr, ptr %t11552
  store ptr %t11553, ptr %v11554
  %t11556 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s290, ptr @.s189, i1 false)
  %t11557 = load ptr, ptr %t11556
  %t11559 = call i32 @strcmp(ptr %t11557, ptr @.s2)
  %t11558 = icmp ne i32 %t11559, 0
  br i1 %t11558, label %then11560, label %else11561
then11560:
  %t11562 = load ptr, ptr %v11554
  %t11563 = call ptr @__niv_cat(ptr %t11562, ptr @.s274)
  %t11564 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s290, ptr @.s189, i1 false)
  %t11565 = load ptr, ptr %t11564
  %t11566 = call ptr @__niv_cat(ptr %t11563, ptr %t11565)
  store ptr %t11566, ptr %v11554
  br label %endif11555
else11561:
  br label %endif11555
endif11555:
  %t11567 = load ptr, ptr %v11473
  %t11568 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s287, ptr @.s189, i1 false)
  %t11569 = load ptr, ptr %t11568
  %t11570 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s288, ptr @.s189, i1 false)
  %t11571 = load ptr, ptr %t11570
  %t11572 = load ptr, ptr %v11554
  %t11573 = load ptr, ptr %v11475
  %t11574 = load i64, ptr %v11476
  %t11575 = call i64 @nv_http_do_f(ptr %t11567, ptr %t11569, ptr %t11571, ptr %t11572, ptr %t11573, i64 %t11574)
  store i64 %t11575, ptr %v11576
  %t11578 = load i64, ptr %v11576
  %t11579 = icmp slt i64 %t11578, 0
  br i1 %t11579, label %then11580, label %else11581
then11580:
  %t11582 = call ptr @nv_net_err()
  %t11583 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11584 = insertvalue { i8, ptr, ptr } %t11583, ptr @.s2, 1
  %t11585 = insertvalue { i8, ptr, ptr } %t11584, ptr %t11582, 2
  ret { i8, ptr, ptr } %t11585
else11581:
  br label %endif11577
endif11577:
  %t11586 = call i64 @nv_http_code()
  store i64 %t11586, ptr %v11587
  %t11589 = load i64, ptr %v11587
  %t11590 = icmp sge i64 %t11589, 300
  store i1 %t11590, ptr %v11591
  br i1 %t11590, label %rhs11592, label %done11593
rhs11592:
  %t11594 = load i64, ptr %v11587
  %t11595 = icmp slt i64 %t11594, 400
  store i1 %t11595, ptr %v11591
  br label %done11593
done11593:
  %t11596 = load i1, ptr %v11591
  br i1 %t11596, label %then11597, label %else11598
then11597:
  %t11599 = call ptr @nv_http_loc()
  store ptr %t11599, ptr %v11600
  %t11602 = load ptr, ptr %v11600
  %t11604 = call i32 @strcmp(ptr %t11602, ptr @.s2)
  %t11603 = icmp ne i32 %t11604, 0
  br i1 %t11603, label %then11605, label %else11606
then11605:
  %t11608 = load i64, ptr %v11477
  %t11609 = icmp sge i64 %t11608, 5
  br i1 %t11609, label %then11610, label %else11611
then11610:
  %t11612 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11613 = insertvalue { i8, ptr, ptr } %t11612, ptr @.s2, 1
  %t11614 = insertvalue { i8, ptr, ptr } %t11613, ptr @.s294, 2
  ret { i8, ptr, ptr } %t11614
else11611:
  br label %endif11607
endif11607:
  %t11615 = load ptr, ptr %v11506
  %t11616 = call ptr @__niv_cat(ptr %t11615, ptr @.s278)
  %t11617 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s287, ptr @.s189, i1 false)
  %t11618 = load ptr, ptr %t11617
  %t11619 = call ptr @__niv_cat(ptr %t11616, ptr %t11618)
  %t11620 = call ptr @__niv_cat(ptr %t11619, ptr @.s68)
  %t11621 = call ptr @"mslot.String.String"(ptr %v11503, ptr @.s288, ptr @.s189, i1 false)
  %t11622 = load ptr, ptr %t11621
  %t11623 = call ptr @__niv_cat(ptr %t11620, ptr %t11622)
  store ptr %t11623, ptr %v11624
  %t11625 = load ptr, ptr %v11624
  %t11626 = call ptr @__niv_cat(ptr %t11625, ptr @.s3)
  %t11627 = load ptr, ptr %v11600
  %t11628 = call ptr @__niv_cat(ptr %t11626, ptr %t11627)
  store ptr %t11628, ptr %v11629
  %t11631 = load ptr, ptr %v11600
  %t11632 = call i64 @nv_find(ptr %t11631, ptr @.s278)
  %t11633 = icmp sge i64 %t11632, 0
  br i1 %t11633, label %then11634, label %else11635
then11634:
  %t11636 = load ptr, ptr %v11600
  store ptr %t11636, ptr %v11629
  br label %endif11630
else11635:
  br label %endif11630
endif11630:
  %t11638 = load ptr, ptr %v11600
  %t11639 = call i32 @nv_starts(ptr %t11638, ptr @.s3)
  %t11640 = icmp ne i32 %t11639, 0
  br i1 %t11640, label %then11641, label %else11642
then11641:
  %t11643 = load ptr, ptr %v11624
  %t11644 = load ptr, ptr %v11600
  %t11645 = call ptr @__niv_cat(ptr %t11643, ptr %t11644)
  store ptr %t11645, ptr %v11629
  br label %endif11637
else11642:
  br label %endif11637
endif11637:
  %t11647 = load i64, ptr %v11587
  %t11648 = icmp eq i64 %t11647, 303
  br i1 %t11648, label %then11649, label %else11650
then11649:
  %t11651 = load ptr, ptr %v11629
  %t11652 = load i64, ptr %v11477
  %t11654 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11652, i64 1)
  %t11653 = extractvalue { i64, i1 } %t11654, 0
  %t11655 = extractvalue { i64, i1 } %t11654, 1
  br i1 %t11655, label %szbad11656, label %szok11657
szbad11656:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11657:
  %t11658 = call { i8, ptr, ptr } @"nv.http_request"(ptr @.s295, ptr %t11651, ptr @.s2, i64 0, i64 %t11653)
  ret { i8, ptr, ptr } %t11658
else11650:
  br label %endif11646
endif11646:
  %t11659 = load ptr, ptr %v11473
  %t11660 = load ptr, ptr %v11629
  %t11661 = load ptr, ptr %v11475
  %t11662 = load i64, ptr %v11476
  %t11663 = load i64, ptr %v11477
  %t11665 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11663, i64 1)
  %t11664 = extractvalue { i64, i1 } %t11665, 0
  %t11666 = extractvalue { i64, i1 } %t11665, 1
  br i1 %t11666, label %szbad11667, label %szok11668
szbad11667:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11668:
  %t11669 = call { i8, ptr, ptr } @"nv.http_request"(ptr %t11659, ptr %t11660, ptr %t11661, i64 %t11662, i64 %t11664)
  ret { i8, ptr, ptr } %t11669
else11606:
  br label %endif11601
endif11601:
  br label %endif11588
else11598:
  br label %endif11588
endif11588:
  %t11671 = load i64, ptr %v11587
  %t11672 = icmp slt i64 %t11671, 200
  store i1 %t11672, ptr %v11673
  br i1 %t11672, label %done11675, label %rhs11674
rhs11674:
  %t11676 = load i64, ptr %v11587
  %t11677 = icmp sge i64 %t11676, 300
  store i1 %t11677, ptr %v11673
  br label %done11675
done11675:
  %t11678 = load i1, ptr %v11673
  br i1 %t11678, label %then11679, label %else11680
then11679:
  %t11681 = load i64, ptr %v11587
  %t11682 = call ptr @__niv_int_str(i64 %t11681)
  %t11683 = call ptr @__niv_cat(ptr @.s296, ptr %t11682)
  %t11684 = call ptr @__niv_cat(ptr %t11683, ptr @.s66)
  %t11685 = call ptr @nv_http_stat()
  %t11686 = call ptr @__niv_cat(ptr %t11684, ptr %t11685)
  %t11687 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11688 = insertvalue { i8, ptr, ptr } %t11687, ptr @.s2, 1
  %t11689 = insertvalue { i8, ptr, ptr } %t11688, ptr %t11686, 2
  ret { i8, ptr, ptr } %t11689
else11680:
  br label %endif11670
endif11670:
  %t11690 = call ptr @nv_http_body()
  %t11691 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11692 = insertvalue { i8, ptr, ptr } %t11691, ptr %t11690, 1
  %t11693 = insertvalue { i8, ptr, ptr } %t11692, ptr null, 2
  ret { i8, ptr, ptr } %t11693
}
define { i8, ptr, ptr } @"nv.http_get"(ptr %a0) {
entry:
  %v11694 = alloca ptr
  store ptr %a0, ptr %v11694
  br label %start
start:
  %t11695 = load ptr, ptr %v11694
  %t11696 = call { i8, ptr, ptr } @"nv.http_request"(ptr @.s295, ptr %t11695, ptr @.s2, i64 0, i64 0)
  ret { i8, ptr, ptr } %t11696
}
define { i8, ptr, ptr } @"nv.http_post"(ptr %a0, ptr %a1) {
entry:
  %v11697 = alloca ptr
  %v11698 = alloca ptr
  store ptr %a0, ptr %v11697
  store ptr %a1, ptr %v11698
  br label %start
start:
  %t11699 = load ptr, ptr %v11697
  %t11700 = load ptr, ptr %v11698
  %t11701 = call { i8, ptr, ptr } @"nv.http_request"(ptr @.s297, ptr %t11699, ptr %t11700, i64 1, i64 0)
  ret { i8, ptr, ptr } %t11701
}
define { i8, ptr, ptr } @"nv.net_send"(ptr %a0, ptr %a1) {
entry:
  %v11702 = alloca ptr
  %v11703 = alloca ptr
  %v11706 = alloca i64
  %v11720 = alloca i64
  %v11734 = alloca ptr
  store ptr %a0, ptr %v11702
  store ptr %a1, ptr %v11703
  br label %start
start:
  %t11704 = load ptr, ptr %v11702
  %t11705 = call i64 @nv_net_connect(ptr %t11704)
  store i64 %t11705, ptr %v11706
  %t11708 = load i64, ptr %v11706
  %t11709 = icmp slt i64 %t11708, 0
  br i1 %t11709, label %then11710, label %else11711
then11710:
  %t11712 = call ptr @nv_net_err()
  %t11713 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11714 = insertvalue { i8, ptr, ptr } %t11713, ptr @.s2, 1
  %t11715 = insertvalue { i8, ptr, ptr } %t11714, ptr %t11712, 2
  ret { i8, ptr, ptr } %t11715
else11711:
  br label %endif11707
endif11707:
  %t11716 = load i64, ptr %v11706
  %t11717 = load ptr, ptr %v11703
  %t11718 = load ptr, ptr %v11702
  %t11719 = call i64 @nv_net_send_all(i64 %t11716, ptr %t11717, ptr %t11718)
  store i64 %t11719, ptr %v11720
  %t11722 = load i64, ptr %v11720
  %t11723 = icmp slt i64 %t11722, 0
  br i1 %t11723, label %then11724, label %else11725
then11724:
  %t11726 = load i64, ptr %v11706
  call void @nv_net_close(i64 %t11726)
  %t11727 = call ptr @nv_net_err()
  %t11728 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11729 = insertvalue { i8, ptr, ptr } %t11728, ptr @.s2, 1
  %t11730 = insertvalue { i8, ptr, ptr } %t11729, ptr %t11727, 2
  ret { i8, ptr, ptr } %t11730
else11725:
  br label %endif11721
endif11721:
  %t11731 = load i64, ptr %v11706
  call void @nv_net_shutdown_write(i64 %t11731)
  %t11732 = load i64, ptr %v11706
  %t11733 = call ptr @nv_net_read_text(i64 %t11732)
  store ptr %t11733, ptr %v11734
  %t11735 = load i64, ptr %v11706
  call void @nv_net_close(i64 %t11735)
  %t11736 = load ptr, ptr %v11734
  %t11737 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11738 = insertvalue { i8, ptr, ptr } %t11737, ptr %t11736, 1
  %t11739 = insertvalue { i8, ptr, ptr } %t11738, ptr null, 2
  ret { i8, ptr, ptr } %t11739
}
define { i8, ptr, ptr } @"nv.net_listen_once"(i64 %a0, ptr %a1) {
entry:
  %v11740 = alloca i64
  %v11741 = alloca ptr
  %v11744 = alloca i64
  %v11756 = alloca i64
  %v11769 = alloca ptr
  store i64 %a0, ptr %v11740
  store ptr %a1, ptr %v11741
  br label %start
start:
  %t11742 = load i64, ptr %v11740
  %t11743 = call i64 @nv_net_listen(i64 %t11742)
  store i64 %t11743, ptr %v11744
  %t11746 = load i64, ptr %v11744
  %t11747 = icmp slt i64 %t11746, 0
  br i1 %t11747, label %then11748, label %else11749
then11748:
  %t11750 = call ptr @nv_net_err()
  %t11751 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11752 = insertvalue { i8, ptr, ptr } %t11751, ptr @.s2, 1
  %t11753 = insertvalue { i8, ptr, ptr } %t11752, ptr %t11750, 2
  ret { i8, ptr, ptr } %t11753
else11749:
  br label %endif11745
endif11745:
  %t11754 = load i64, ptr %v11744
  %t11755 = call i64 @nv_net_accept(i64 %t11754)
  store i64 %t11755, ptr %v11756
  %t11758 = load i64, ptr %v11756
  %t11759 = icmp slt i64 %t11758, 0
  br i1 %t11759, label %then11760, label %else11761
then11760:
  %t11762 = load i64, ptr %v11744
  call void @nv_net_close(i64 %t11762)
  %t11763 = call ptr @nv_net_err()
  %t11764 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11765 = insertvalue { i8, ptr, ptr } %t11764, ptr @.s2, 1
  %t11766 = insertvalue { i8, ptr, ptr } %t11765, ptr %t11763, 2
  ret { i8, ptr, ptr } %t11766
else11761:
  br label %endif11757
endif11757:
  %t11767 = load i64, ptr %v11756
  %t11768 = call ptr @nv_net_read_some(i64 %t11767)
  store ptr %t11768, ptr %v11769
  %t11770 = load i64, ptr %v11756
  %t11771 = load ptr, ptr %v11741
  call void @nv_net_reply(i64 %t11770, ptr %t11771)
  %t11772 = load i64, ptr %v11744
  call void @nv_net_close(i64 %t11772)
  %t11773 = load ptr, ptr %v11769
  %t11774 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11775 = insertvalue { i8, ptr, ptr } %t11774, ptr %t11773, 1
  %t11776 = insertvalue { i8, ptr, ptr } %t11775, ptr null, 2
  ret { i8, ptr, ptr } %t11776
}
define { i8, ptr, ptr } @"nv.process_run"(ptr %a0, %List %a1) {
entry:
  %v11777 = alloca ptr
  %v11778 = alloca %List
  %v11785 = alloca i64
  store ptr %a0, ptr %v11777
  store %List %a1, ptr %v11778
  br label %start
start:
  %t11779 = load ptr, ptr %v11777
  %t11780 = trunc i64 1 to i32
  %t11781 = call ptr @nv_chr_str(i32 %t11780)
  %t11782 = load %List, ptr %v11778
  %t11783 = call ptr @"join.String"(%List %t11782, ptr %t11781)
  %t11784 = call i64 @nv_proc_run(ptr %t11779, ptr %t11783)
  store i64 %t11784, ptr %v11785
  %t11787 = load i64, ptr %v11785
  %t11788 = icmp eq i64 %t11787, 0
  br i1 %t11788, label %then11789, label %else11790
then11789:
  %t11791 = call ptr @nv_proc_out()
  %t11792 = insertvalue { i8, ptr, ptr } undef, i8 1, 0
  %t11793 = insertvalue { i8, ptr, ptr } %t11792, ptr %t11791, 1
  %t11794 = insertvalue { i8, ptr, ptr } %t11793, ptr null, 2
  ret { i8, ptr, ptr } %t11794
else11790:
  br label %endif11786
endif11786:
  %t11796 = load i64, ptr %v11785
  %t11797 = icmp eq i64 %t11796, 1
  br i1 %t11797, label %then11798, label %else11799
then11798:
  %t11800 = call ptr @nv_proc_err()
  %t11801 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11802 = insertvalue { i8, ptr, ptr } %t11801, ptr @.s2, 1
  %t11803 = insertvalue { i8, ptr, ptr } %t11802, ptr %t11800, 2
  ret { i8, ptr, ptr } %t11803
else11799:
  br label %endif11795
endif11795:
  %t11804 = call ptr @nv_proc_why()
  %t11805 = insertvalue { i8, ptr, ptr } undef, i8 0, 0
  %t11806 = insertvalue { i8, ptr, ptr } %t11805, ptr @.s2, 1
  %t11807 = insertvalue { i8, ptr, ptr } %t11806, ptr %t11804, 2
  ret { i8, ptr, ptr } %t11807
}
define { i8, ptr, ptr } @"nv.process_shell"(ptr %a0) {
entry:
  %v11808 = alloca ptr
  %v11809 = alloca %List
  %v11810 = alloca ptr
  %v11812 = alloca ptr
  store ptr %a0, ptr %v11808
  br label %start
start:
  store %List zeroinitializer, ptr %v11809
  store ptr @.s298, ptr %v11810
  call void @__niv_push(ptr %v11809, ptr %v11810, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t11811 = load ptr, ptr %v11808
  store ptr %t11811, ptr %v11812
  call void @__niv_push(ptr %v11809, ptr %v11812, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t11813 = load %List, ptr %v11809
  %t11814 = call { i8, ptr, ptr } @"nv.process_run"(ptr @.s235, %List %t11813)
  ret { i8, ptr, ptr } %t11814
}
define { i8, i64, ptr } @"nv.process_show"(ptr %a0, %List %a1) {
entry:
  %v11815 = alloca ptr
  %v11816 = alloca %List
  %v11823 = alloca i64
  store ptr %a0, ptr %v11815
  store %List %a1, ptr %v11816
  br label %start
start:
  %t11817 = load ptr, ptr %v11815
  %t11818 = trunc i64 1 to i32
  %t11819 = call ptr @nv_chr_str(i32 %t11818)
  %t11820 = load %List, ptr %v11816
  %t11821 = call ptr @"join.String"(%List %t11820, ptr %t11819)
  %t11822 = call i64 @nv_proc_show(ptr %t11817, ptr %t11821)
  store i64 %t11822, ptr %v11823
  %t11825 = load i64, ptr %v11823
  %t11826 = sub i64 0, 2
  %t11827 = icmp eq i64 %t11825, %t11826
  br i1 %t11827, label %then11828, label %else11829
then11828:
  %t11830 = call ptr @nv_proc_why()
  %t11831 = insertvalue { i8, i64, ptr } undef, i8 0, 0
  %t11832 = insertvalue { i8, i64, ptr } %t11831, i64 0, 1
  %t11833 = insertvalue { i8, i64, ptr } %t11832, ptr %t11830, 2
  ret { i8, i64, ptr } %t11833
else11829:
  br label %endif11824
endif11824:
  %t11834 = load i64, ptr %v11823
  %t11835 = insertvalue { i8, i64, ptr } undef, i8 1, 0
  %t11836 = insertvalue { i8, i64, ptr } %t11835, i64 %t11834, 1
  %t11837 = insertvalue { i8, i64, ptr } %t11836, ptr null, 2
  ret { i8, i64, ptr } %t11837
}
define ptr @"nv.db_esc"(ptr %a0) {
entry:
  %v11838 = alloca ptr
  %v11839 = alloca %List
  %v11841 = alloca %List
  %v11845 = alloca i64
  %v11854 = alloca i32
  %v11857 = alloca i64
  %v11866 = alloca ptr
  %v11873 = alloca ptr
  %v11880 = alloca ptr
  %v11887 = alloca ptr
  %v11890 = alloca ptr
  store ptr %a0, ptr %v11838
  br label %start
start:
  store %List zeroinitializer, ptr %v11839
  %t11840 = load ptr, ptr %v11838
  call void @nv_chars(ptr %v11841, ptr %t11840)
  %t11842 = load %List, ptr %v11841
  %t11843 = extractvalue %List %t11842, 0
  %t11844 = extractvalue %List %t11842, 2
  store i64 0, ptr %v11845
  br label %fhead11846
fhead11846:
  %t11850 = load i64, ptr %v11845
  %t11851 = icmp slt i64 %t11850, %t11843
  br i1 %t11851, label %fbody11847, label %fdone11849
fbody11847:
  %t11852 = getelementptr i32, ptr %t11844, i64 %t11850
  %t11853 = load i32, ptr %t11852
  store i32 %t11853, ptr %v11854
  %t11855 = load i32, ptr %v11854
  %t11856 = zext i32 %t11855 to i64
  store i64 %t11856, ptr %v11857
  %t11859 = load i64, ptr %v11857
  %t11860 = icmp eq i64 %t11859, 92
  br i1 %t11860, label %then11861, label %else11862
then11861:
  %t11863 = call ptr @"nv.j_bs"()
  %t11864 = call ptr @"nv.j_bs"()
  %t11865 = call ptr @__niv_cat(ptr %t11863, ptr %t11864)
  store ptr %t11865, ptr %v11866
  call void @__niv_push(ptr %v11839, ptr %v11866, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11858
else11862:
  %t11867 = load i64, ptr %v11857
  %t11868 = icmp eq i64 %t11867, 9
  br i1 %t11868, label %then11869, label %else11870
then11869:
  %t11871 = call ptr @"nv.j_bs"()
  %t11872 = call ptr @__niv_cat(ptr %t11871, ptr @.s187)
  store ptr %t11872, ptr %v11873
  call void @__niv_push(ptr %v11839, ptr %v11873, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11858
else11870:
  %t11874 = load i64, ptr %v11857
  %t11875 = icmp eq i64 %t11874, 10
  br i1 %t11875, label %then11876, label %else11877
then11876:
  %t11878 = call ptr @"nv.j_bs"()
  %t11879 = call ptr @__niv_cat(ptr %t11878, ptr @.s171)
  store ptr %t11879, ptr %v11880
  call void @__niv_push(ptr %v11839, ptr %v11880, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11858
else11877:
  %t11881 = load i64, ptr %v11857
  %t11882 = icmp eq i64 %t11881, 13
  br i1 %t11882, label %then11883, label %else11884
then11883:
  %t11885 = call ptr @"nv.j_bs"()
  %t11886 = call ptr @__niv_cat(ptr %t11885, ptr @.s186)
  store ptr %t11886, ptr %v11887
  call void @__niv_push(ptr %v11839, ptr %v11887, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11858
else11884:
  %t11888 = load i32, ptr %v11854
  %t11889 = call ptr @nv_chr_str(i32 %t11888)
  store ptr %t11889, ptr %v11890
  call void @__niv_push(ptr %v11839, ptr %v11890, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11858
endif11858:
  br label %fstep11848
fstep11848:
  %t11891 = load i64, ptr %v11845
  %t11892 = add i64 %t11891, 1
  store i64 %t11892, ptr %v11845
  br label %fhead11846
fdone11849:
  %t11893 = load %List, ptr %v11839
  %t11894 = call ptr @"join.String"(%List %t11893, ptr @.s2)
  ret ptr %t11894
}
define ptr @"nv.db_unesc"(ptr %a0) {
entry:
  %v11895 = alloca ptr
  %v11896 = alloca %List
  %v11898 = alloca %List
  %v11900 = alloca %List
  %v11901 = alloca i64
  %v11918 = alloca i64
  %v11950 = alloca i64
  %v11958 = alloca ptr
  %v11965 = alloca ptr
  %v11972 = alloca ptr
  %v11987 = alloca ptr
  %v12003 = alloca ptr
  store ptr %a0, ptr %v11895
  br label %start
start:
  store %List zeroinitializer, ptr %v11896
  %t11897 = load ptr, ptr %v11895
  call void @nv_chars(ptr %v11898, ptr %t11897)
  %t11899 = load %List, ptr %v11898
  store %List %t11899, ptr %v11900
  store i64 0, ptr %v11901
  br label %head11902
head11902:
  %t11905 = load i64, ptr %v11901
  %t11906 = load %List, ptr %v11900
  %t11907 = extractvalue %List %t11906, 0
  %t11908 = icmp slt i64 %t11905, %t11907
  br i1 %t11908, label %body11903, label %done11904
body11903:
  %t11909 = load i64, ptr %v11901
  %t11910 = getelementptr %List, ptr %v11900, i32 0, i32 0
  %t11911 = load i64, ptr %t11910
  %t11912 = call i64 @__niv_idx(i64 %t11911, i64 %t11909, ptr @.s4)
  %t11913 = getelementptr %List, ptr %v11900, i32 0, i32 2
  %t11914 = load ptr, ptr %t11913
  %t11915 = getelementptr i32, ptr %t11914, i64 %t11912
  %t11916 = load i32, ptr %t11915
  %t11917 = zext i32 %t11916 to i64
  store i64 %t11917, ptr %v11918
  %t11920 = load i64, ptr %v11918
  %t11921 = icmp eq i64 %t11920, 92
  br i1 %t11921, label %then11922, label %else11923
then11922:
  %t11925 = load i64, ptr %v11901
  %t11927 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11925, i64 1)
  %t11926 = extractvalue { i64, i1 } %t11927, 0
  %t11928 = extractvalue { i64, i1 } %t11927, 1
  br i1 %t11928, label %szbad11929, label %szok11930
szbad11929:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11930:
  %t11931 = load %List, ptr %v11900
  %t11932 = extractvalue %List %t11931, 0
  %t11933 = icmp slt i64 %t11926, %t11932
  br i1 %t11933, label %then11934, label %else11935
then11934:
  %t11936 = load i64, ptr %v11901
  %t11938 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11936, i64 1)
  %t11937 = extractvalue { i64, i1 } %t11938, 0
  %t11939 = extractvalue { i64, i1 } %t11938, 1
  br i1 %t11939, label %szbad11940, label %szok11941
szbad11940:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11941:
  %t11942 = getelementptr %List, ptr %v11900, i32 0, i32 0
  %t11943 = load i64, ptr %t11942
  %t11944 = call i64 @__niv_idx(i64 %t11943, i64 %t11937, ptr @.s4)
  %t11945 = getelementptr %List, ptr %v11900, i32 0, i32 2
  %t11946 = load ptr, ptr %t11945
  %t11947 = getelementptr i32, ptr %t11946, i64 %t11944
  %t11948 = load i32, ptr %t11947
  %t11949 = zext i32 %t11948 to i64
  store i64 %t11949, ptr %v11950
  %t11952 = load i64, ptr %v11950
  %t11953 = icmp eq i64 %t11952, 116
  br i1 %t11953, label %then11954, label %else11955
then11954:
  %t11956 = trunc i64 9 to i32
  %t11957 = call ptr @nv_chr_str(i32 %t11956)
  store ptr %t11957, ptr %v11958
  call void @__niv_push(ptr %v11896, ptr %v11958, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11951
else11955:
  %t11959 = load i64, ptr %v11950
  %t11960 = icmp eq i64 %t11959, 110
  br i1 %t11960, label %then11961, label %else11962
then11961:
  %t11963 = trunc i64 10 to i32
  %t11964 = call ptr @nv_chr_str(i32 %t11963)
  store ptr %t11964, ptr %v11965
  call void @__niv_push(ptr %v11896, ptr %v11965, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11951
else11962:
  %t11966 = load i64, ptr %v11950
  %t11967 = icmp eq i64 %t11966, 114
  br i1 %t11967, label %then11968, label %else11969
then11968:
  %t11970 = trunc i64 13 to i32
  %t11971 = call ptr @nv_chr_str(i32 %t11970)
  store ptr %t11971, ptr %v11972
  call void @__niv_push(ptr %v11896, ptr %v11972, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11951
else11969:
  %t11973 = load i64, ptr %v11901
  %t11975 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11973, i64 1)
  %t11974 = extractvalue { i64, i1 } %t11975, 0
  %t11976 = extractvalue { i64, i1 } %t11975, 1
  br i1 %t11976, label %szbad11977, label %szok11978
szbad11977:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11978:
  %t11979 = getelementptr %List, ptr %v11900, i32 0, i32 0
  %t11980 = load i64, ptr %t11979
  %t11981 = call i64 @__niv_idx(i64 %t11980, i64 %t11974, ptr @.s4)
  %t11982 = getelementptr %List, ptr %v11900, i32 0, i32 2
  %t11983 = load ptr, ptr %t11982
  %t11984 = getelementptr i32, ptr %t11983, i64 %t11981
  %t11985 = load i32, ptr %t11984
  %t11986 = call ptr @nv_chr_str(i32 %t11985)
  store ptr %t11986, ptr %v11987
  call void @__niv_push(ptr %v11896, ptr %v11987, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif11951
endif11951:
  br label %endif11924
else11935:
  br label %endif11924
endif11924:
  %t11988 = load i64, ptr %v11901
  %t11990 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11988, i64 2)
  %t11989 = extractvalue { i64, i1 } %t11990, 0
  %t11991 = extractvalue { i64, i1 } %t11990, 1
  br i1 %t11991, label %szbad11992, label %szok11993
szbad11992:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok11993:
  store i64 %t11989, ptr %v11901
  br label %endif11919
else11923:
  %t11994 = load i64, ptr %v11901
  %t11995 = getelementptr %List, ptr %v11900, i32 0, i32 0
  %t11996 = load i64, ptr %t11995
  %t11997 = call i64 @__niv_idx(i64 %t11996, i64 %t11994, ptr @.s4)
  %t11998 = getelementptr %List, ptr %v11900, i32 0, i32 2
  %t11999 = load ptr, ptr %t11998
  %t12000 = getelementptr i32, ptr %t11999, i64 %t11997
  %t12001 = load i32, ptr %t12000
  %t12002 = call ptr @nv_chr_str(i32 %t12001)
  store ptr %t12002, ptr %v12003
  call void @__niv_push(ptr %v11896, ptr %v12003, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t12004 = load i64, ptr %v11901
  %t12006 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t12004, i64 1)
  %t12005 = extractvalue { i64, i1 } %t12006, 0
  %t12007 = extractvalue { i64, i1 } %t12006, 1
  br i1 %t12007, label %szbad12008, label %szok12009
szbad12008:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12009:
  store i64 %t12005, ptr %v11901
  br label %endif11919
endif11919:
  br label %head11902
done11904:
  %t12010 = load %List, ptr %v11896
  %t12011 = call ptr @"join.String"(%List %t12010, ptr @.s2)
  ret ptr %t12011
}
define { %List, %List } @"nv.db_all"(ptr %a0) {
entry:
  %v12012 = alloca ptr
  %v12013 = alloca { %List, %List }
  %v12015 = alloca { %List, %List }
  %v12018 = alloca { i8, ptr, ptr }
  %v12036 = alloca ptr
  %v12038 = alloca %List
  %v12042 = alloca i64
  %v12051 = alloca ptr
  %v12053 = alloca ptr
  %v12075 = alloca i64
  store ptr %a0, ptr %v12012
  br label %start
start:
  store { %List, %List } zeroinitializer, ptr %v12013
  %t12014 = load { %List, %List }, ptr %v12013
  store { %List, %List } %t12014, ptr %v12015
  %t12016 = load ptr, ptr %v12012
  %t12017 = call { i8, ptr, ptr } @"nv.fread"(ptr %t12016)
  store { i8, ptr, ptr } %t12017, ptr %v12018
  %t12020 = load { i8, ptr, ptr }, ptr %v12018
  %t12021 = extractvalue { i8, ptr, ptr } %t12020, 0
  %t12022 = icmp ne i8 %t12021, 0
  %t12023 = xor i1 %t12022, true
  br i1 %t12023, label %then12024, label %else12025
then12024:
  %t12026 = load { %List, %List }, ptr %v12015
  %t12027 = call { %List, %List } @"clone.Map_of_String_to_String"({ %List, %List } %t12026)
  ret { %List, %List } %t12027
else12025:
  br label %endif12019
endif12019:
  %t12028 = load { i8, ptr, ptr }, ptr %v12018
  %t12029 = extractvalue { i8, ptr, ptr } %t12028, 0
  %t12030 = icmp ne i8 %t12029, 0
  br i1 %t12030, label %unwok12031, label %unwbad12032
unwbad12032:
  %t12033 = extractvalue { i8, ptr, ptr } %t12028, 2
  %t12034 = call ptr @__niv_cat(ptr @.s61, ptr %t12033)
  call void @__niv_crash(ptr %t12034)
  unreachable
unwok12031:
  %t12035 = extractvalue { i8, ptr, ptr } %t12028, 1
  store ptr %t12035, ptr %v12036
  %t12037 = load ptr, ptr %v12036
  call void @nv_split(ptr %v12038, ptr %t12037, ptr @.s190)
  %t12039 = load %List, ptr %v12038
  %t12040 = extractvalue %List %t12039, 0
  %t12041 = extractvalue %List %t12039, 2
  store i64 0, ptr %v12042
  br label %fhead12043
fhead12043:
  %t12047 = load i64, ptr %v12042
  %t12048 = icmp slt i64 %t12047, %t12040
  br i1 %t12048, label %fbody12044, label %fdone12046
fbody12044:
  %t12049 = getelementptr ptr, ptr %t12041, i64 %t12047
  %t12050 = load ptr, ptr %t12049
  store ptr %t12050, ptr %v12051
  %t12052 = load ptr, ptr %v12051
  store ptr %t12052, ptr %v12053
  %t12055 = load ptr, ptr %v12053
  %t12056 = trunc i64 13 to i32
  %t12057 = call ptr @nv_chr_str(i32 %t12056)
  %t12058 = call i32 @nv_ends(ptr %t12055, ptr %t12057)
  %t12059 = icmp ne i32 %t12058, 0
  br i1 %t12059, label %then12060, label %else12061
then12060:
  %t12062 = load ptr, ptr %v12053
  %t12063 = load ptr, ptr %v12053
  %t12064 = call i64 @__niv_ulen(ptr %t12063)
  %t12066 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12064, i64 1)
  %t12065 = extractvalue { i64, i1 } %t12066, 0
  %t12067 = extractvalue { i64, i1 } %t12066, 1
  br i1 %t12067, label %szbad12068, label %szok12069
szbad12068:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12069:
  %t12070 = call ptr @nv_slice(ptr %t12062, i64 0, i64 %t12065)
  store ptr %t12070, ptr %v12053
  br label %endif12054
else12061:
  br label %endif12054
endif12054:
  %t12071 = load ptr, ptr %v12053
  %t12072 = trunc i64 9 to i32
  %t12073 = call ptr @nv_chr_str(i32 %t12072)
  %t12074 = call i64 @nv_find(ptr %t12071, ptr %t12073)
  store i64 %t12074, ptr %v12075
  %t12077 = load i64, ptr %v12075
  %t12078 = icmp sge i64 %t12077, 0
  br i1 %t12078, label %then12079, label %else12080
then12079:
  %t12081 = load ptr, ptr %v12053
  %t12082 = load i64, ptr %v12075
  %t12084 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t12082, i64 1)
  %t12083 = extractvalue { i64, i1 } %t12084, 0
  %t12085 = extractvalue { i64, i1 } %t12084, 1
  br i1 %t12085, label %szbad12086, label %szok12087
szbad12086:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12087:
  %t12088 = load ptr, ptr %v12053
  %t12089 = call i64 @__niv_ulen(ptr %t12088)
  %t12090 = call ptr @nv_slice(ptr %t12081, i64 %t12083, i64 %t12089)
  %t12091 = call ptr @"nv.db_unesc"(ptr %t12090)
  %t12092 = load ptr, ptr %v12053
  %t12093 = load i64, ptr %v12075
  %t12094 = call ptr @nv_slice(ptr %t12092, i64 0, i64 %t12093)
  %t12095 = call ptr @"nv.db_unesc"(ptr %t12094)
  %t12096 = call ptr @"mslot.String.String"(ptr %v12015, ptr %t12095, ptr @.s230, i1 true)
  store ptr %t12091, ptr %t12096
  br label %endif12076
else12080:
  br label %endif12076
endif12076:
  br label %fstep12045
fstep12045:
  %t12097 = load i64, ptr %v12042
  %t12098 = add i64 %t12097, 1
  store i64 %t12098, ptr %v12042
  br label %fhead12043
fdone12046:
  %t12099 = load { %List, %List }, ptr %v12015
  %t12100 = call { %List, %List } @"clone.Map_of_String_to_String"({ %List, %List } %t12099)
  ret { %List, %List } %t12100
}
define { i8, i1, ptr } @"nv.db_save"(ptr %a0, { %List, %List } %a1) {
entry:
  %v12101 = alloca ptr
  %v12102 = alloca { %List, %List }
  %v12103 = alloca %List
  %v12108 = alloca i64
  %v12117 = alloca ptr
  %v12131 = alloca ptr
  %v12136 = alloca ptr
  %v12141 = alloca { i8, i1, ptr }
  %v12153 = alloca ptr
  %v12165 = alloca { i8, i1, ptr }
  store ptr %a0, ptr %v12101
  store { %List, %List } %a1, ptr %v12102
  br label %start
start:
  store %List zeroinitializer, ptr %v12103
  %t12104 = load %List, ptr %v12102
  %t12105 = call %List @"clone.List_of_String"(%List %t12104)
  %t12106 = extractvalue %List %t12105, 0
  %t12107 = extractvalue %List %t12105, 2
  store i64 0, ptr %v12108
  br label %fhead12109
fhead12109:
  %t12113 = load i64, ptr %v12108
  %t12114 = icmp slt i64 %t12113, %t12106
  br i1 %t12114, label %fbody12110, label %fdone12112
fbody12110:
  %t12115 = getelementptr ptr, ptr %t12107, i64 %t12113
  %t12116 = load ptr, ptr %t12115
  store ptr %t12116, ptr %v12117
  %t12118 = load ptr, ptr %v12117
  %t12119 = call ptr @"nv.db_esc"(ptr %t12118)
  %t12120 = trunc i64 9 to i32
  %t12121 = call ptr @nv_chr_str(i32 %t12120)
  %t12122 = call ptr @__niv_cat(ptr %t12119, ptr %t12121)
  %t12123 = load ptr, ptr %v12117
  %t12124 = call ptr @"mslot.String.String"(ptr %v12102, ptr %t12123, ptr @.s230, i1 false)
  %t12125 = load ptr, ptr %t12124
  %t12126 = call ptr @"nv.db_esc"(ptr %t12125)
  %t12127 = call ptr @__niv_cat(ptr %t12122, ptr %t12126)
  %t12128 = trunc i64 10 to i32
  %t12129 = call ptr @nv_chr_str(i32 %t12128)
  %t12130 = call ptr @__niv_cat(ptr %t12127, ptr %t12129)
  store ptr %t12130, ptr %v12131
  call void @__niv_push(ptr %v12103, ptr %v12131, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %fstep12111
fstep12111:
  %t12132 = load i64, ptr %v12108
  %t12133 = add i64 %t12132, 1
  store i64 %t12133, ptr %v12108
  br label %fhead12109
fdone12112:
  %t12134 = load ptr, ptr %v12101
  %t12135 = call ptr @__niv_cat(ptr %t12134, ptr @.s304)
  store ptr %t12135, ptr %v12136
  %t12137 = load ptr, ptr %v12136
  %t12138 = load %List, ptr %v12103
  %t12139 = call ptr @"join.String"(%List %t12138, ptr @.s2)
  %t12140 = call { i8, i1, ptr } @"nv.fwrite_wb"(ptr %t12137, ptr %t12139)
  store { i8, i1, ptr } %t12140, ptr %v12141
  %t12143 = load { i8, i1, ptr }, ptr %v12141
  %t12144 = extractvalue { i8, i1, ptr } %t12143, 0
  %t12145 = icmp ne i8 %t12144, 0
  %t12146 = xor i1 %t12145, true
  br i1 %t12146, label %then12147, label %else12148
then12147:
  %t12149 = load { i8, i1, ptr }, ptr %v12141
  %t12150 = extractvalue { i8, i1, ptr } %t12149, 0
  %t12151 = icmp ne i8 %t12150, 0
  %t12152 = extractvalue { i8, i1, ptr } %t12149, 2
  store ptr %t12152, ptr %v12153
  %t12154 = load ptr, ptr %v12153
  %t12155 = load ptr, ptr %v12136
  %t12156 = load ptr, ptr %v12101
  %t12157 = call ptr @nv_replace(ptr %t12154, ptr %t12155, ptr %t12156)
  %t12158 = insertvalue { i8, i1, ptr } undef, i8 0, 0
  %t12159 = insertvalue { i8, i1, ptr } %t12158, i1 false, 1
  %t12160 = insertvalue { i8, i1, ptr } %t12159, ptr %t12157, 2
  ret { i8, i1, ptr } %t12160
else12148:
  br label %endif12142
endif12142:
  %t12161 = load ptr, ptr %v12136
  %t12162 = load ptr, ptr %v12101
  %t12163 = call i32 @rename(ptr %t12161, ptr %t12162)
  %t12164 = call { i8, i1, ptr } @"nv.fstat_move"(ptr %t12161, i32 %t12163)
  store { i8, i1, ptr } %t12164, ptr %v12165
  %t12167 = load { i8, i1, ptr }, ptr %v12165
  %t12168 = extractvalue { i8, i1, ptr } %t12167, 0
  %t12169 = icmp ne i8 %t12168, 0
  %t12170 = xor i1 %t12169, true
  br i1 %t12170, label %then12171, label %else12172
then12171:
  %t12173 = load { i8, i1, ptr }, ptr %v12165
  %t12174 = extractvalue { i8, i1, ptr } %t12173, 0
  %t12175 = icmp ne i8 %t12174, 0
  %t12176 = extractvalue { i8, i1, ptr } %t12173, 2
  %t12177 = insertvalue { i8, i1, ptr } undef, i8 0, 0
  %t12178 = insertvalue { i8, i1, ptr } %t12177, i1 false, 1
  %t12179 = insertvalue { i8, i1, ptr } %t12178, ptr %t12176, 2
  ret { i8, i1, ptr } %t12179
else12172:
  br label %endif12166
endif12166:
  %t12180 = insertvalue { i8, i1, ptr } undef, i8 1, 0
  %t12181 = insertvalue { i8, i1, ptr } %t12180, i1 false, 1
  %t12182 = insertvalue { i8, i1, ptr } %t12181, ptr null, 2
  ret { i8, i1, ptr } %t12182
}
define { i8, i1, ptr } @"nv.db_set"(ptr %a0, ptr %a1, ptr %a2) {
entry:
  %v12183 = alloca ptr
  %v12184 = alloca ptr
  %v12185 = alloca ptr
  %v12188 = alloca { %List, %List }
  store ptr %a0, ptr %v12183
  store ptr %a1, ptr %v12184
  store ptr %a2, ptr %v12185
  br label %start
start:
  %t12186 = load ptr, ptr %v12183
  %t12187 = call { %List, %List } @"nv.db_all"(ptr %t12186)
  store { %List, %List } %t12187, ptr %v12188
  %t12189 = load ptr, ptr %v12185
  %t12190 = load ptr, ptr %v12184
  %t12191 = call ptr @"mslot.String.String"(ptr %v12188, ptr %t12190, ptr @.s230, i1 true)
  store ptr %t12189, ptr %t12191
  %t12192 = load ptr, ptr %v12183
  %t12193 = load { %List, %List }, ptr %v12188
  %t12194 = call { i8, i1, ptr } @"nv.db_save"(ptr %t12192, { %List, %List } %t12193)
  ret { i8, i1, ptr } %t12194
}
define { i8, ptr } @"nv.db_get"(ptr %a0, ptr %a1) {
entry:
  %v12195 = alloca ptr
  %v12196 = alloca ptr
  %v12199 = alloca { %List, %List }
  %v12202 = alloca { %List, %List }
  store ptr %a0, ptr %v12195
  store ptr %a1, ptr %v12196
  br label %start
start:
  %t12197 = load ptr, ptr %v12195
  %t12198 = call { %List, %List } @"nv.db_all"(ptr %t12197)
  store { %List, %List } %t12198, ptr %v12199
  %t12201 = load { %List, %List }, ptr %v12199
  store { %List, %List } %t12201, ptr %v12202
  %t12203 = load ptr, ptr %v12196
  %t12206 = call i1 @"mhas.String"(ptr %v12202, ptr %t12203)
  br i1 %t12206, label %then12207, label %else12208
then12207:
  %t12209 = load ptr, ptr %v12196
  %t12210 = call ptr @"mslot.String.String"(ptr %v12199, ptr %t12209, ptr @.s230, i1 false)
  %t12211 = load ptr, ptr %t12210
  %t12212 = insertvalue { i8, ptr } undef, i8 1, 0
  %t12213 = insertvalue { i8, ptr } %t12212, ptr %t12211, 1
  ret { i8, ptr } %t12213
else12208:
  br label %endif12200
endif12200:
  %t12214 = insertvalue { i8, ptr } undef, i8 0, 0
  %t12215 = insertvalue { i8, ptr } %t12214, ptr @.s2, 1
  ret { i8, ptr } %t12215
}
define i1 @"nv.db_has"(ptr %a0, ptr %a1) {
entry:
  %v12216 = alloca ptr
  %v12217 = alloca ptr
  %v12220 = alloca { %List, %List }
  %v12222 = alloca { %List, %List }
  store ptr %a0, ptr %v12216
  store ptr %a1, ptr %v12217
  br label %start
start:
  %t12218 = load ptr, ptr %v12216
  %t12219 = call { %List, %List } @"nv.db_all"(ptr %t12218)
  store { %List, %List } %t12219, ptr %v12220
  %t12221 = load { %List, %List }, ptr %v12220
  store { %List, %List } %t12221, ptr %v12222
  %t12223 = load ptr, ptr %v12217
  %t12224 = call i1 @"mhas.String"(ptr %v12222, ptr %t12223)
  ret i1 %t12224
}
define { i8, i1, ptr } @"nv.db_remove"(ptr %a0, ptr %a1) {
entry:
  %v12225 = alloca ptr
  %v12226 = alloca ptr
  %v12229 = alloca { %List, %List }
  store ptr %a0, ptr %v12225
  store ptr %a1, ptr %v12226
  br label %start
start:
  %t12227 = load ptr, ptr %v12225
  %t12228 = call { %List, %List } @"nv.db_all"(ptr %t12227)
  store { %List, %List } %t12228, ptr %v12229
  %t12230 = load ptr, ptr %v12226
  %t12233 = call { i8, ptr } @"mget.String.String"(ptr %v12229, ptr %t12230, i1 true)
  %t12234 = load ptr, ptr %v12225
  %t12235 = load { %List, %List }, ptr %v12229
  %t12236 = call { i8, i1, ptr } @"nv.db_save"(ptr %t12234, { %List, %List } %t12235)
  ret { i8, i1, ptr } %t12236
}
define %List @"nv.db_keys"(ptr %a0) {
entry:
  %v12237 = alloca ptr
  %v12240 = alloca { %List, %List }
  store ptr %a0, ptr %v12237
  br label %start
start:
  %t12238 = load ptr, ptr %v12237
  %t12239 = call { %List, %List } @"nv.db_all"(ptr %t12238)
  store { %List, %List } %t12239, ptr %v12240
  %t12241 = load %List, ptr %v12240
  %t12242 = call %List @"clone.List_of_String"(%List %t12241)
  ret %List %t12242
}
define i64 @"nv.db_count"(ptr %a0) {
entry:
  %v12243 = alloca ptr
  %v12246 = alloca { %List, %List }
  store ptr %a0, ptr %v12243
  br label %start
start:
  %t12244 = load ptr, ptr %v12243
  %t12245 = call { %List, %List } @"nv.db_all"(ptr %t12244)
  store { %List, %List } %t12245, ptr %v12246
  %t12247 = load { %List, %List }, ptr %v12246
  %t12248 = extractvalue { %List, %List } %t12247, 0
  %t12249 = extractvalue %List %t12248, 0
  ret i64 %t12249
}
define { i8, i1, ptr } @"nv.db_clear"(ptr %a0) {
entry:
  %v12250 = alloca ptr
  %v12251 = alloca { %List, %List }
  %v12253 = alloca { %List, %List }
  store ptr %a0, ptr %v12250
  br label %start
start:
  store { %List, %List } zeroinitializer, ptr %v12251
  %t12252 = load { %List, %List }, ptr %v12251
  store { %List, %List } %t12252, ptr %v12253
  %t12254 = load ptr, ptr %v12250
  %t12255 = load { %List, %List }, ptr %v12253
  %t12256 = call { i8, i1, ptr } @"nv.db_save"(ptr %t12254, { %List, %List } %t12255)
  ret { i8, i1, ptr } %t12256
}
define ptr @"nv.text_center"(ptr %a0, i64 %a1, i32 %a2) {
entry:
  %v12257 = alloca ptr
  %v12258 = alloca i64
  %v12259 = alloca i32
  %v12261 = alloca %List
  %v12264 = alloca i64
  %v12283 = alloca i64
  %v12297 = alloca i64
  %v12298 = alloca %List
  %v12300 = alloca i64
  %v12301 = alloca i64
  %v12311 = alloca ptr
  %v12315 = alloca ptr
  %v12317 = alloca i64
  %v12318 = alloca i64
  %v12328 = alloca ptr
  store ptr %a0, ptr %v12257
  store i64 %a1, ptr %v12258
  store i32 %a2, ptr %v12259
  br label %start
start:
  %t12260 = load ptr, ptr %v12257
  call void @nv_chars(ptr %v12261, ptr %t12260)
  %t12262 = load %List, ptr %v12261
  %t12263 = extractvalue %List %t12262, 0
  store i64 %t12263, ptr %v12264
  %t12266 = load i64, ptr %v12264
  %t12267 = load i64, ptr %v12258
  %t12268 = icmp sge i64 %t12266, %t12267
  br i1 %t12268, label %then12269, label %else12270
then12269:
  %t12271 = load ptr, ptr %v12257
  ret ptr %t12271
else12270:
  br label %endif12265
endif12265:
  %t12272 = load i64, ptr %v12258
  %t12273 = load i64, ptr %v12264
  %t12275 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12272, i64 %t12273)
  %t12274 = extractvalue { i64, i1 } %t12275, 0
  %t12276 = extractvalue { i64, i1 } %t12275, 1
  br i1 %t12276, label %szbad12277, label %szok12278
szbad12277:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12278:
  %t12280 = icmp eq i64 2, 0
  br i1 %t12280, label %div012281, label %divok12282
div012281:
  call void @__niv_div0()
  unreachable
divok12282:
  %t12279 = sdiv i64 %t12274, 2
  store i64 %t12279, ptr %v12283
  %t12284 = load i64, ptr %v12258
  %t12285 = load i64, ptr %v12264
  %t12287 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12284, i64 %t12285)
  %t12286 = extractvalue { i64, i1 } %t12287, 0
  %t12288 = extractvalue { i64, i1 } %t12287, 1
  br i1 %t12288, label %szbad12289, label %szok12290
szbad12289:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12290:
  %t12291 = load i64, ptr %v12283
  %t12293 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12286, i64 %t12291)
  %t12292 = extractvalue { i64, i1 } %t12293, 0
  %t12294 = extractvalue { i64, i1 } %t12293, 1
  br i1 %t12294, label %szbad12295, label %szok12296
szbad12295:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12296:
  store i64 %t12292, ptr %v12297
  store %List zeroinitializer, ptr %v12298
  %t12299 = load i64, ptr %v12283
  store i64 0, ptr %v12300
  store i64 %t12299, ptr %v12301
  br label %chead12302
chead12302:
  %t12306 = load i64, ptr %v12300
  %t12307 = load i64, ptr %v12301
  %t12308 = icmp slt i64 %t12306, %t12307
  br i1 %t12308, label %cbody12303, label %cdone12305
cbody12303:
  %t12309 = load i32, ptr %v12259
  %t12310 = call ptr @nv_chr_str(i32 %t12309)
  store ptr %t12310, ptr %v12311
  call void @__niv_push(ptr %v12298, ptr %v12311, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep12304
cstep12304:
  %t12312 = load i64, ptr %v12300
  %t12313 = add i64 %t12312, 1
  store i64 %t12313, ptr %v12300
  br label %chead12302
cdone12305:
  %t12314 = load ptr, ptr %v12257
  store ptr %t12314, ptr %v12315
  call void @__niv_push(ptr %v12298, ptr %v12315, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %t12316 = load i64, ptr %v12297
  store i64 0, ptr %v12317
  store i64 %t12316, ptr %v12318
  br label %chead12319
chead12319:
  %t12323 = load i64, ptr %v12317
  %t12324 = load i64, ptr %v12318
  %t12325 = icmp slt i64 %t12323, %t12324
  br i1 %t12325, label %cbody12320, label %cdone12322
cbody12320:
  %t12326 = load i32, ptr %v12259
  %t12327 = call ptr @nv_chr_str(i32 %t12326)
  store ptr %t12327, ptr %v12328
  call void @__niv_push(ptr %v12298, ptr %v12328, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep12321
cstep12321:
  %t12329 = load i64, ptr %v12317
  %t12330 = add i64 %t12329, 1
  store i64 %t12330, ptr %v12317
  br label %chead12319
cdone12322:
  %t12331 = load %List, ptr %v12298
  %t12332 = call ptr @"join.String"(%List %t12331, ptr @.s2)
  ret ptr %t12332
}
define ptr @"nv.text_center_s"(ptr %a0, i64 %a1, ptr %a2) {
entry:
  %v12333 = alloca ptr
  %v12334 = alloca i64
  %v12335 = alloca ptr
  %v12337 = alloca %List
  %v12339 = alloca %List
  store ptr %a0, ptr %v12333
  store i64 %a1, ptr %v12334
  store ptr %a2, ptr %v12335
  br label %start
start:
  %t12336 = load ptr, ptr %v12335
  call void @nv_chars(ptr %v12337, ptr %t12336)
  %t12338 = load %List, ptr %v12337
  store %List %t12338, ptr %v12339
  %t12341 = load %List, ptr %v12339
  %t12342 = extractvalue %List %t12341, 0
  %t12343 = icmp eq i64 %t12342, 0
  br i1 %t12343, label %then12344, label %else12345
then12344:
  %t12346 = load ptr, ptr %v12333
  %t12347 = load i64, ptr %v12334
  %t12348 = trunc i64 32 to i32
  %t12349 = call ptr @"nv.text_center"(ptr %t12346, i64 %t12347, i32 %t12348)
  ret ptr %t12349
else12345:
  br label %endif12340
endif12340:
  %t12350 = load ptr, ptr %v12333
  %t12351 = load i64, ptr %v12334
  %t12352 = getelementptr %List, ptr %v12339, i32 0, i32 0
  %t12353 = load i64, ptr %t12352
  %t12354 = call i64 @__niv_idx(i64 %t12353, i64 0, ptr @.s4)
  %t12355 = getelementptr %List, ptr %v12339, i32 0, i32 2
  %t12356 = load ptr, ptr %t12355
  %t12357 = getelementptr i32, ptr %t12356, i64 %t12354
  %t12358 = load i32, ptr %t12357
  %t12359 = call ptr @"nv.text_center"(ptr %t12350, i64 %t12351, i32 %t12358)
  ret ptr %t12359
}
define ptr @"nv.text_digits"(i64 %a0, i64 %a1, i64 %a2) {
entry:
  %v12360 = alloca i64
  %v12361 = alloca i64
  %v12362 = alloca i64
  %v12363 = alloca ptr
  %v12365 = alloca %List
  %v12367 = alloca %List
  %v12378 = alloca i64
  %v12379 = alloca %List
  %v12380 = alloca i1
  %v12392 = alloca i64
  %v12412 = alloca i64
  %v12431 = alloca ptr
  store i64 %a0, ptr %v12360
  store i64 %a1, ptr %v12361
  store i64 %a2, ptr %v12362
  br label %start
start:
  store ptr @.s184, ptr %v12363
  %t12364 = load ptr, ptr %v12363
  call void @nv_chars(ptr %v12365, ptr %t12364)
  %t12366 = load %List, ptr %v12365
  store %List %t12366, ptr %v12367
  %t12369 = load i64, ptr %v12362
  %t12370 = icmp uge i64 %t12369, 64
  br i1 %t12370, label %szbad12371, label %szok12372
szbad12371:
  call void @__niv_crash(ptr @.s227)
  unreachable
szok12372:
  %t12368 = shl i64 1, %t12369
  %t12374 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12368, i64 1)
  %t12373 = extractvalue { i64, i1 } %t12374, 0
  %t12375 = extractvalue { i64, i1 } %t12374, 1
  br i1 %t12375, label %szbad12376, label %szok12377
szbad12376:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12377:
  store i64 %t12373, ptr %v12378
  store %List zeroinitializer, ptr %v12379
  store i1 false, ptr %v12380
  %t12381 = load i64, ptr %v12361
  %t12382 = load i64, ptr %v12362
  %t12384 = icmp eq i64 %t12382, 0
  br i1 %t12384, label %div012385, label %divok12386
div012385:
  call void @__niv_div0()
  unreachable
divok12386:
  %t12383 = sdiv i64 %t12381, %t12382
  %t12388 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12383, i64 1)
  %t12387 = extractvalue { i64, i1 } %t12388, 0
  %t12389 = extractvalue { i64, i1 } %t12388, 1
  br i1 %t12389, label %szbad12390, label %szok12391
szbad12390:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12391:
  store i64 %t12387, ptr %v12392
  br label %head12393
head12393:
  %t12396 = load i64, ptr %v12392
  %t12397 = icmp sge i64 %t12396, 0
  br i1 %t12397, label %body12394, label %done12395
body12394:
  %t12398 = load i64, ptr %v12360
  %t12400 = load i64, ptr %v12392
  %t12401 = load i64, ptr %v12362
  %t12403 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t12400, i64 %t12401)
  %t12402 = extractvalue { i64, i1 } %t12403, 0
  %t12404 = extractvalue { i64, i1 } %t12403, 1
  br i1 %t12404, label %szbad12405, label %szok12406
szbad12405:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok12406:
  %t12407 = icmp uge i64 %t12402, 64
  br i1 %t12407, label %szbad12408, label %szok12409
szbad12408:
  call void @__niv_crash(ptr @.s226)
  unreachable
szok12409:
  %t12399 = ashr i64 %t12398, %t12402
  %t12411 = load i64, ptr %v12378
  %t12410 = and i64 %t12399, %t12411
  store i64 %t12410, ptr %v12412
  %t12414 = load i64, ptr %v12412
  %t12415 = icmp ne i64 %t12414, 0
  br i1 %t12415, label %then12416, label %else12417
then12416:
  store i1 true, ptr %v12380
  br label %endif12413
else12417:
  br label %endif12413
endif12413:
  %t12419 = load i1, ptr %v12380
  br i1 %t12419, label %then12420, label %else12421
then12420:
  %t12422 = load i64, ptr %v12412
  %t12423 = getelementptr %List, ptr %v12367, i32 0, i32 0
  %t12424 = load i64, ptr %t12423
  %t12425 = call i64 @__niv_idx(i64 %t12424, i64 %t12422, ptr @.s185)
  %t12426 = getelementptr %List, ptr %v12367, i32 0, i32 2
  %t12427 = load ptr, ptr %t12426
  %t12428 = getelementptr i32, ptr %t12427, i64 %t12425
  %t12429 = load i32, ptr %t12428
  %t12430 = call ptr @nv_chr_str(i32 %t12429)
  store ptr %t12430, ptr %v12431
  call void @__niv_push(ptr %v12379, ptr %v12431, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif12418
else12421:
  br label %endif12418
endif12418:
  %t12432 = load i64, ptr %v12392
  %t12434 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12432, i64 1)
  %t12433 = extractvalue { i64, i1 } %t12434, 0
  %t12435 = extractvalue { i64, i1 } %t12434, 1
  br i1 %t12435, label %szbad12436, label %szok12437
szbad12436:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12437:
  store i64 %t12433, ptr %v12392
  br label %head12393
done12395:
  %t12439 = load %List, ptr %v12379
  %t12440 = extractvalue %List %t12439, 0
  %t12441 = icmp eq i64 %t12440, 0
  br i1 %t12441, label %then12442, label %else12443
then12442:
  ret ptr @.s11
else12443:
  br label %endif12438
endif12438:
  %t12444 = load %List, ptr %v12379
  %t12445 = call ptr @"join.String"(%List %t12444, ptr @.s2)
  ret ptr %t12445
}
define ptr @"nv.text_hex"(i64 %a0) {
entry:
  %v12446 = alloca i64
  store i64 %a0, ptr %v12446
  br label %start
start:
  %t12447 = load i64, ptr %v12446
  %t12448 = call ptr @"nv.text_digits"(i64 %t12447, i64 64, i64 4)
  ret ptr %t12448
}
define ptr @"nv.text_binary"(i64 %a0) {
entry:
  %v12449 = alloca i64
  store i64 %a0, ptr %v12449
  br label %start
start:
  %t12450 = load i64, ptr %v12449
  %t12451 = call ptr @"nv.text_digits"(i64 %t12450, i64 64, i64 1)
  ret ptr %t12451
}
define ptr @"nv.text_pad"(ptr %a0, i64 %a1) {
entry:
  %v12452 = alloca ptr
  %v12453 = alloca i64
  %v12455 = alloca ptr
  store ptr %a0, ptr %v12452
  store i64 %a1, ptr %v12453
  br label %start
start:
  %t12454 = load ptr, ptr %v12452
  store ptr %t12454, ptr %v12455
  br label %head12456
head12456:
  %t12459 = load ptr, ptr %v12455
  %t12460 = call i64 @__niv_ulen(ptr %t12459)
  %t12461 = load i64, ptr %v12453
  %t12462 = icmp slt i64 %t12460, %t12461
  br i1 %t12462, label %body12457, label %done12458
body12457:
  %t12463 = load ptr, ptr %v12455
  %t12464 = call ptr @__niv_cat(ptr @.s11, ptr %t12463)
  store ptr %t12464, ptr %v12455
  br label %head12456
done12458:
  %t12465 = load ptr, ptr %v12455
  ret ptr %t12465
}
define ptr @"nv.text_hex128"(i64 %a0, i64 %a1) {
entry:
  %v12466 = alloca i64
  %v12467 = alloca i64
  store i64 %a0, ptr %v12466
  store i64 %a1, ptr %v12467
  br label %start
start:
  %t12469 = load i64, ptr %v12466
  %t12470 = icmp eq i64 %t12469, 0
  br i1 %t12470, label %then12471, label %else12472
then12471:
  %t12473 = load i64, ptr %v12467
  %t12474 = call ptr @"nv.text_hex"(i64 %t12473)
  ret ptr %t12474
else12472:
  br label %endif12468
endif12468:
  %t12475 = load i64, ptr %v12466
  %t12476 = call ptr @"nv.text_hex"(i64 %t12475)
  %t12477 = load i64, ptr %v12467
  %t12478 = call ptr @"nv.text_hex"(i64 %t12477)
  %t12479 = call ptr @"nv.text_pad"(ptr %t12478, i64 16)
  %t12480 = call ptr @__niv_cat(ptr %t12476, ptr %t12479)
  ret ptr %t12480
}
define ptr @"nv.text_binary128"(i64 %a0, i64 %a1) {
entry:
  %v12481 = alloca i64
  %v12482 = alloca i64
  store i64 %a0, ptr %v12481
  store i64 %a1, ptr %v12482
  br label %start
start:
  %t12484 = load i64, ptr %v12481
  %t12485 = icmp eq i64 %t12484, 0
  br i1 %t12485, label %then12486, label %else12487
then12486:
  %t12488 = load i64, ptr %v12482
  %t12489 = call ptr @"nv.text_binary"(i64 %t12488)
  ret ptr %t12489
else12487:
  br label %endif12483
endif12483:
  %t12490 = load i64, ptr %v12481
  %t12491 = call ptr @"nv.text_binary"(i64 %t12490)
  %t12492 = load i64, ptr %v12482
  %t12493 = call ptr @"nv.text_binary"(i64 %t12492)
  %t12494 = call ptr @"nv.text_pad"(ptr %t12493, i64 64)
  %t12495 = call ptr @__niv_cat(ptr %t12491, ptr %t12494)
  ret ptr %t12495
}
define ptr @"nv.text_commas"(i64 %a0) {
entry:
  %v12496 = alloca i64
  %v12499 = alloca ptr
  %v12503 = alloca i1
  %v12513 = alloca %List
  %v12515 = alloca %List
  %v12516 = alloca %List
  %v12519 = alloca i64
  %v12520 = alloca i64
  %v12531 = alloca i1
  %v12550 = alloca ptr
  %v12560 = alloca ptr
  %v12565 = alloca ptr
  store i64 %a0, ptr %v12496
  br label %start
start:
  %t12497 = load i64, ptr %v12496
  %t12498 = call ptr @__niv_int_str(i64 %t12497)
  store ptr %t12498, ptr %v12499
  %t12500 = load ptr, ptr %v12499
  %t12501 = call i32 @nv_starts(ptr %t12500, ptr @.s67)
  %t12502 = icmp ne i32 %t12501, 0
  store i1 %t12502, ptr %v12503
  %t12505 = load i1, ptr %v12503
  br i1 %t12505, label %then12506, label %else12507
then12506:
  %t12508 = load ptr, ptr %v12499
  %t12509 = load ptr, ptr %v12499
  %t12510 = call i64 @__niv_ulen(ptr %t12509)
  %t12511 = call ptr @nv_slice(ptr %t12508, i64 1, i64 %t12510)
  store ptr %t12511, ptr %v12499
  br label %endif12504
else12507:
  br label %endif12504
endif12504:
  %t12512 = load ptr, ptr %v12499
  call void @nv_chars(ptr %v12513, ptr %t12512)
  %t12514 = load %List, ptr %v12513
  store %List %t12514, ptr %v12515
  store %List zeroinitializer, ptr %v12516
  %t12517 = load %List, ptr %v12515
  %t12518 = extractvalue %List %t12517, 0
  store i64 0, ptr %v12519
  store i64 %t12518, ptr %v12520
  br label %chead12521
chead12521:
  %t12525 = load i64, ptr %v12519
  %t12526 = load i64, ptr %v12520
  %t12527 = icmp slt i64 %t12525, %t12526
  br i1 %t12527, label %cbody12522, label %cdone12524
cbody12522:
  %t12529 = load i64, ptr %v12519
  %t12530 = icmp sgt i64 %t12529, 0
  store i1 %t12530, ptr %v12531
  br i1 %t12530, label %rhs12532, label %done12533
rhs12532:
  %t12534 = load %List, ptr %v12515
  %t12535 = extractvalue %List %t12534, 0
  %t12536 = load i64, ptr %v12519
  %t12538 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t12535, i64 %t12536)
  %t12537 = extractvalue { i64, i1 } %t12538, 0
  %t12539 = extractvalue { i64, i1 } %t12538, 1
  br i1 %t12539, label %szbad12540, label %szok12541
szbad12540:
  call void @__niv_crash(ptr @.s5)
  unreachable
szok12541:
  %t12543 = icmp eq i64 3, 0
  br i1 %t12543, label %div012544, label %divok12545
div012544:
  call void @__niv_div0()
  unreachable
divok12545:
  %t12542 = srem i64 %t12537, 3
  %t12546 = icmp eq i64 %t12542, 0
  store i1 %t12546, ptr %v12531
  br label %done12533
done12533:
  %t12547 = load i1, ptr %v12531
  br i1 %t12547, label %then12548, label %else12549
then12548:
  store ptr @.s195, ptr %v12550
  call void @__niv_push(ptr %v12516, ptr %v12550, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %endif12528
else12549:
  br label %endif12528
endif12528:
  %t12551 = load i64, ptr %v12519
  %t12552 = getelementptr %List, ptr %v12515, i32 0, i32 0
  %t12553 = load i64, ptr %t12552
  %t12554 = call i64 @__niv_idx(i64 %t12553, i64 %t12551, ptr @.s4)
  %t12555 = getelementptr %List, ptr %v12515, i32 0, i32 2
  %t12556 = load ptr, ptr %t12555
  %t12557 = getelementptr i32, ptr %t12556, i64 %t12554
  %t12558 = load i32, ptr %t12557
  %t12559 = call ptr @nv_chr_str(i32 %t12558)
  store ptr %t12559, ptr %v12560
  call void @__niv_push(ptr %v12516, ptr %v12560, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  br label %cstep12523
cstep12523:
  %t12561 = load i64, ptr %v12519
  %t12562 = add i64 %t12561, 1
  store i64 %t12562, ptr %v12519
  br label %chead12521
cdone12524:
  %t12563 = load %List, ptr %v12516
  %t12564 = call ptr @"join.String"(%List %t12563, ptr @.s2)
  store ptr %t12564, ptr %v12565
  %t12567 = load i1, ptr %v12503
  br i1 %t12567, label %then12568, label %else12569
then12568:
  %t12570 = load ptr, ptr %v12565
  %t12571 = call ptr @__niv_cat(ptr @.s67, ptr %t12570)
  ret ptr %t12571
else12569:
  br label %endif12566
endif12566:
  %t12572 = load ptr, ptr %v12565
  ret ptr %t12572
}
define ptr @"nv.fmt_exp_c"(ptr %a0, i1 %a1) {
entry:
  %v12573 = alloca ptr
  %v12574 = alloca i1
  %v12577 = alloca i64
  %v12587 = alloca ptr
  %v12598 = alloca ptr
  %v12602 = alloca i1
  %v12605 = alloca i1
  %v12624 = alloca i1
  %v12635 = alloca ptr
  %v12640 = alloca ptr
  store ptr %a0, ptr %v12573
  store i1 %a1, ptr %v12574
  br label %start
start:
  %t12575 = load ptr, ptr %v12573
  %t12576 = call i64 @nv_find(ptr %t12575, ptr @.s181)
  store i64 %t12576, ptr %v12577
  %t12579 = load i64, ptr %v12577
  %t12580 = icmp slt i64 %t12579, 0
  br i1 %t12580, label %then12581, label %else12582
then12581:
  %t12583 = load ptr, ptr %v12573
  ret ptr %t12583
else12582:
  br label %endif12578
endif12578:
  %t12584 = load ptr, ptr %v12573
  %t12585 = load i64, ptr %v12577
  %t12586 = call ptr @nv_slice(ptr %t12584, i64 0, i64 %t12585)
  store ptr %t12586, ptr %v12587
  %t12588 = load ptr, ptr %v12573
  %t12589 = load i64, ptr %v12577
  %t12591 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t12589, i64 1)
  %t12590 = extractvalue { i64, i1 } %t12591, 0
  %t12592 = extractvalue { i64, i1 } %t12591, 1
  br i1 %t12592, label %szbad12593, label %szok12594
szbad12593:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12594:
  %t12595 = load ptr, ptr %v12573
  %t12596 = call i64 @__niv_ulen(ptr %t12595)
  %t12597 = call ptr @nv_slice(ptr %t12588, i64 %t12590, i64 %t12596)
  store ptr %t12597, ptr %v12598
  %t12599 = load ptr, ptr %v12598
  %t12600 = call i32 @nv_starts(ptr %t12599, ptr @.s67)
  %t12601 = icmp ne i32 %t12600, 0
  store i1 %t12601, ptr %v12602
  %t12604 = load i1, ptr %v12602
  store i1 %t12604, ptr %v12605
  br i1 %t12604, label %done12607, label %rhs12606
rhs12606:
  %t12608 = load ptr, ptr %v12598
  %t12609 = call i32 @nv_starts(ptr %t12608, ptr @.s308)
  %t12610 = icmp ne i32 %t12609, 0
  store i1 %t12610, ptr %v12605
  br label %done12607
done12607:
  %t12611 = load i1, ptr %v12605
  br i1 %t12611, label %then12612, label %else12613
then12612:
  %t12614 = load ptr, ptr %v12598
  %t12615 = load ptr, ptr %v12598
  %t12616 = call i64 @__niv_ulen(ptr %t12615)
  %t12617 = call ptr @nv_slice(ptr %t12614, i64 1, i64 %t12616)
  store ptr %t12617, ptr %v12598
  br label %endif12603
else12613:
  br label %endif12603
endif12603:
  br label %head12618
head12618:
  %t12621 = load ptr, ptr %v12598
  %t12622 = call i64 @__niv_ulen(ptr %t12621)
  %t12623 = icmp sgt i64 %t12622, 1
  store i1 %t12623, ptr %v12624
  br i1 %t12623, label %rhs12625, label %done12626
rhs12625:
  %t12627 = load ptr, ptr %v12598
  %t12628 = call i32 @nv_starts(ptr %t12627, ptr @.s11)
  %t12629 = icmp ne i32 %t12628, 0
  store i1 %t12629, ptr %v12624
  br label %done12626
done12626:
  %t12630 = load i1, ptr %v12624
  br i1 %t12630, label %body12619, label %done12620
body12619:
  %t12631 = load ptr, ptr %v12598
  %t12632 = load ptr, ptr %v12598
  %t12633 = call i64 @__niv_ulen(ptr %t12632)
  %t12634 = call ptr @nv_slice(ptr %t12631, i64 1, i64 %t12633)
  store ptr %t12634, ptr %v12598
  br label %head12618
done12620:
  store ptr @.s181, ptr %v12635
  %t12637 = load i1, ptr %v12574
  br i1 %t12637, label %then12638, label %else12639
then12638:
  store ptr @.s182, ptr %v12635
  br label %endif12636
else12639:
  br label %endif12636
endif12636:
  store ptr @.s2, ptr %v12640
  %t12642 = load i1, ptr %v12602
  br i1 %t12642, label %then12643, label %else12644
then12643:
  store ptr @.s67, ptr %v12640
  br label %endif12641
else12644:
  br label %endif12641
endif12641:
  %t12645 = load ptr, ptr %v12587
  %t12646 = load ptr, ptr %v12635
  %t12647 = call ptr @__niv_cat(ptr %t12645, ptr %t12646)
  %t12648 = load ptr, ptr %v12640
  %t12649 = call ptr @__niv_cat(ptr %t12647, ptr %t12648)
  %t12650 = load ptr, ptr %v12598
  %t12651 = call ptr @__niv_cat(ptr %t12649, ptr %t12650)
  ret ptr %t12651
}
define i128 @"nv.wide_sum_u64"(%List %a0) {
entry:
  %v12652 = alloca %List
  %v12660 = alloca i128
  %v12664 = alloca i64
  %v12673 = alloca i128
  store %List %a0, ptr %v12652
  br label %start
start:
  %t12653 = sext i64 0 to i128
  %t12654 = icmp slt i128 %t12653, 0
  br i1 %t12654, label %szbad12655, label %szok12656
szbad12655:
  call void @__niv_crash(ptr @.s309)
  unreachable
szok12656:
  %t12657 = icmp sgt i128 %t12653, 18446744073709551615
  br i1 %t12657, label %szbad12658, label %szok12659
szbad12658:
  call void @__niv_crash(ptr @.s310)
  unreachable
szok12659:
  store i128 %t12653, ptr %v12660
  %t12661 = load %List, ptr %v12652
  %t12662 = extractvalue %List %t12661, 0
  %t12663 = extractvalue %List %t12661, 2
  store i64 0, ptr %v12664
  br label %fhead12665
fhead12665:
  %t12669 = load i64, ptr %v12664
  %t12670 = icmp slt i64 %t12669, %t12662
  br i1 %t12670, label %fbody12666, label %fdone12668
fbody12666:
  %t12671 = getelementptr i128, ptr %t12663, i64 %t12669
  %t12672 = load i128, ptr %t12671
  store i128 %t12672, ptr %v12673
  %t12674 = load i128, ptr %v12660
  %t12675 = load i128, ptr %v12673
  %t12677 = call { i128, i1 } @llvm.uadd.with.overflow.i128(i128 %t12674, i128 %t12675)
  %t12676 = extractvalue { i128, i1 } %t12677, 0
  %t12678 = extractvalue { i128, i1 } %t12677, 1
  br i1 %t12678, label %szbad12679, label %szok12680
szbad12679:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12680:
  %t12681 = icmp ugt i128 %t12676, 18446744073709551615
  br i1 %t12681, label %szbad12682, label %szok12683
szbad12682:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12683:
  store i128 %t12676, ptr %v12660
  br label %fstep12667
fstep12667:
  %t12684 = load i64, ptr %v12664
  %t12685 = add i64 %t12684, 1
  store i64 %t12685, ptr %v12664
  br label %fhead12665
fdone12668:
  %t12686 = load i128, ptr %v12660
  ret i128 %t12686
}
define i128 @"nv.wide_product_u64"(%List %a0) {
entry:
  %v12687 = alloca %List
  %v12695 = alloca i128
  %v12699 = alloca i64
  %v12708 = alloca i128
  store %List %a0, ptr %v12687
  br label %start
start:
  %t12688 = sext i64 1 to i128
  %t12689 = icmp slt i128 %t12688, 0
  br i1 %t12689, label %szbad12690, label %szok12691
szbad12690:
  call void @__niv_crash(ptr @.s309)
  unreachable
szok12691:
  %t12692 = icmp sgt i128 %t12688, 18446744073709551615
  br i1 %t12692, label %szbad12693, label %szok12694
szbad12693:
  call void @__niv_crash(ptr @.s310)
  unreachable
szok12694:
  store i128 %t12688, ptr %v12695
  %t12696 = load %List, ptr %v12687
  %t12697 = extractvalue %List %t12696, 0
  %t12698 = extractvalue %List %t12696, 2
  store i64 0, ptr %v12699
  br label %fhead12700
fhead12700:
  %t12704 = load i64, ptr %v12699
  %t12705 = icmp slt i64 %t12704, %t12697
  br i1 %t12705, label %fbody12701, label %fdone12703
fbody12701:
  %t12706 = getelementptr i128, ptr %t12698, i64 %t12704
  %t12707 = load i128, ptr %t12706
  store i128 %t12707, ptr %v12708
  %t12709 = load i128, ptr %v12695
  %t12710 = load i128, ptr %v12708
  %t12712 = call { i128, i1 } @llvm.umul.with.overflow.i128(i128 %t12709, i128 %t12710)
  %t12711 = extractvalue { i128, i1 } %t12712, 0
  %t12713 = extractvalue { i128, i1 } %t12712, 1
  br i1 %t12713, label %szbad12714, label %szok12715
szbad12714:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok12715:
  %t12716 = icmp ugt i128 %t12711, 18446744073709551615
  br i1 %t12716, label %szbad12717, label %szok12718
szbad12717:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok12718:
  store i128 %t12711, ptr %v12695
  br label %fstep12702
fstep12702:
  %t12719 = load i64, ptr %v12699
  %t12720 = add i64 %t12719, 1
  store i64 %t12720, ptr %v12699
  br label %fhead12700
fdone12703:
  %t12721 = load i128, ptr %v12695
  ret i128 %t12721
}
define i128 @"nv.wide_min_u64"(%List %a0) {
entry:
  %v12722 = alloca %List
  %v12738 = alloca i128
  %v12742 = alloca i64
  %v12751 = alloca i128
  store %List %a0, ptr %v12722
  br label %start
start:
  %t12724 = load %List, ptr %v12722
  %t12725 = extractvalue %List %t12724, 0
  %t12726 = icmp eq i64 %t12725, 0
  br i1 %t12726, label %then12727, label %else12728
then12727:
  %t12730 = call ptr @__niv_cat(ptr @.s311, ptr @.s2)
  call void @__niv_crash(ptr %t12730)
  unreachable
else12728:
  br label %endif12723
endif12723:
  %t12731 = getelementptr %List, ptr %v12722, i32 0, i32 0
  %t12732 = load i64, ptr %t12731
  %t12733 = call i64 @__niv_idx(i64 %t12732, i64 0, ptr @.s196)
  %t12734 = getelementptr %List, ptr %v12722, i32 0, i32 2
  %t12735 = load ptr, ptr %t12734
  %t12736 = getelementptr i128, ptr %t12735, i64 %t12733
  %t12737 = load i128, ptr %t12736
  store i128 %t12737, ptr %v12738
  %t12739 = load %List, ptr %v12722
  %t12740 = extractvalue %List %t12739, 0
  %t12741 = extractvalue %List %t12739, 2
  store i64 0, ptr %v12742
  br label %fhead12743
fhead12743:
  %t12747 = load i64, ptr %v12742
  %t12748 = icmp slt i64 %t12747, %t12740
  br i1 %t12748, label %fbody12744, label %fdone12746
fbody12744:
  %t12749 = getelementptr i128, ptr %t12741, i64 %t12747
  %t12750 = load i128, ptr %t12749
  store i128 %t12750, ptr %v12751
  %t12753 = load i128, ptr %v12751
  %t12754 = load i128, ptr %v12738
  %t12755 = icmp ult i128 %t12753, %t12754
  br i1 %t12755, label %then12756, label %else12757
then12756:
  %t12758 = load i128, ptr %v12751
  store i128 %t12758, ptr %v12738
  br label %endif12752
else12757:
  br label %endif12752
endif12752:
  br label %fstep12745
fstep12745:
  %t12759 = load i64, ptr %v12742
  %t12760 = add i64 %t12759, 1
  store i64 %t12760, ptr %v12742
  br label %fhead12743
fdone12746:
  %t12761 = load i128, ptr %v12738
  ret i128 %t12761
}
define i128 @"nv.wide_max_u64"(%List %a0) {
entry:
  %v12762 = alloca %List
  %v12778 = alloca i128
  %v12782 = alloca i64
  %v12791 = alloca i128
  store %List %a0, ptr %v12762
  br label %start
start:
  %t12764 = load %List, ptr %v12762
  %t12765 = extractvalue %List %t12764, 0
  %t12766 = icmp eq i64 %t12765, 0
  br i1 %t12766, label %then12767, label %else12768
then12767:
  %t12770 = call ptr @__niv_cat(ptr @.s313, ptr @.s2)
  call void @__niv_crash(ptr %t12770)
  unreachable
else12768:
  br label %endif12763
endif12763:
  %t12771 = getelementptr %List, ptr %v12762, i32 0, i32 0
  %t12772 = load i64, ptr %t12771
  %t12773 = call i64 @__niv_idx(i64 %t12772, i64 0, ptr @.s196)
  %t12774 = getelementptr %List, ptr %v12762, i32 0, i32 2
  %t12775 = load ptr, ptr %t12774
  %t12776 = getelementptr i128, ptr %t12775, i64 %t12773
  %t12777 = load i128, ptr %t12776
  store i128 %t12777, ptr %v12778
  %t12779 = load %List, ptr %v12762
  %t12780 = extractvalue %List %t12779, 0
  %t12781 = extractvalue %List %t12779, 2
  store i64 0, ptr %v12782
  br label %fhead12783
fhead12783:
  %t12787 = load i64, ptr %v12782
  %t12788 = icmp slt i64 %t12787, %t12780
  br i1 %t12788, label %fbody12784, label %fdone12786
fbody12784:
  %t12789 = getelementptr i128, ptr %t12781, i64 %t12787
  %t12790 = load i128, ptr %t12789
  store i128 %t12790, ptr %v12791
  %t12793 = load i128, ptr %v12791
  %t12794 = load i128, ptr %v12778
  %t12795 = icmp ugt i128 %t12793, %t12794
  br i1 %t12795, label %then12796, label %else12797
then12796:
  %t12798 = load i128, ptr %v12791
  store i128 %t12798, ptr %v12778
  br label %endif12792
else12797:
  br label %endif12792
endif12792:
  br label %fstep12785
fstep12785:
  %t12799 = load i64, ptr %v12782
  %t12800 = add i64 %t12799, 1
  store i64 %t12800, ptr %v12782
  br label %fhead12783
fdone12786:
  %t12801 = load i128, ptr %v12778
  ret i128 %t12801
}
define double @"nv.wide_average_u64"(%List %a0) {
entry:
  %v12802 = alloca %List
  %v12812 = alloca double
  %v12816 = alloca i64
  %v12825 = alloca i128
  store %List %a0, ptr %v12802
  br label %start
start:
  %t12804 = load %List, ptr %v12802
  %t12805 = extractvalue %List %t12804, 0
  %t12806 = icmp eq i64 %t12805, 0
  br i1 %t12806, label %then12807, label %else12808
then12807:
  %t12810 = call ptr @__niv_cat(ptr @.s176, ptr @.s2)
  call void @__niv_crash(ptr %t12810)
  unreachable
else12808:
  br label %endif12803
endif12803:
  %t12811 = call double @strtod(ptr @.s73, ptr null)
  store double %t12811, ptr %v12812
  %t12813 = load %List, ptr %v12802
  %t12814 = extractvalue %List %t12813, 0
  %t12815 = extractvalue %List %t12813, 2
  store i64 0, ptr %v12816
  br label %fhead12817
fhead12817:
  %t12821 = load i64, ptr %v12816
  %t12822 = icmp slt i64 %t12821, %t12814
  br i1 %t12822, label %fbody12818, label %fdone12820
fbody12818:
  %t12823 = getelementptr i128, ptr %t12815, i64 %t12821
  %t12824 = load i128, ptr %t12823
  store i128 %t12824, ptr %v12825
  %t12826 = load double, ptr %v12812
  %t12827 = load i128, ptr %v12825
  %t12828 = uitofp i128 %t12827 to double
  %t12829 = fadd double %t12826, %t12828
  store double %t12829, ptr %v12812
  br label %fstep12819
fstep12819:
  %t12830 = load i64, ptr %v12816
  %t12831 = add i64 %t12830, 1
  store i64 %t12831, ptr %v12816
  br label %fhead12817
fdone12820:
  %t12832 = load double, ptr %v12812
  %t12833 = load %List, ptr %v12802
  %t12834 = extractvalue %List %t12833, 0
  %t12835 = sitofp i64 %t12834 to double
  %t12836 = fdiv double %t12832, %t12835
  ret double %t12836
}
define i128 @"nv.wide_sum_i128"(%List %a0) {
entry:
  %v12837 = alloca %List
  %v12839 = alloca i128
  %v12843 = alloca i64
  %v12852 = alloca i128
  store %List %a0, ptr %v12837
  br label %start
start:
  %t12838 = sext i64 0 to i128
  store i128 %t12838, ptr %v12839
  %t12840 = load %List, ptr %v12837
  %t12841 = extractvalue %List %t12840, 0
  %t12842 = extractvalue %List %t12840, 2
  store i64 0, ptr %v12843
  br label %fhead12844
fhead12844:
  %t12848 = load i64, ptr %v12843
  %t12849 = icmp slt i64 %t12848, %t12841
  br i1 %t12849, label %fbody12845, label %fdone12847
fbody12845:
  %t12850 = getelementptr i128, ptr %t12842, i64 %t12848
  %t12851 = load i128, ptr %t12850
  store i128 %t12851, ptr %v12852
  %t12853 = load i128, ptr %v12839
  %t12854 = load i128, ptr %v12852
  %t12856 = call { i128, i1 } @llvm.sadd.with.overflow.i128(i128 %t12853, i128 %t12854)
  %t12855 = extractvalue { i128, i1 } %t12856, 0
  %t12857 = extractvalue { i128, i1 } %t12856, 1
  br i1 %t12857, label %szbad12858, label %szok12859
szbad12858:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok12859:
  store i128 %t12855, ptr %v12839
  br label %fstep12846
fstep12846:
  %t12860 = load i64, ptr %v12843
  %t12861 = add i64 %t12860, 1
  store i64 %t12861, ptr %v12843
  br label %fhead12844
fdone12847:
  %t12862 = load i128, ptr %v12839
  ret i128 %t12862
}
define i128 @"nv.wide_product_i128"(%List %a0) {
entry:
  %v12863 = alloca %List
  %v12865 = alloca i128
  %v12869 = alloca i64
  %v12878 = alloca i128
  store %List %a0, ptr %v12863
  br label %start
start:
  %t12864 = sext i64 1 to i128
  store i128 %t12864, ptr %v12865
  %t12866 = load %List, ptr %v12863
  %t12867 = extractvalue %List %t12866, 0
  %t12868 = extractvalue %List %t12866, 2
  store i64 0, ptr %v12869
  br label %fhead12870
fhead12870:
  %t12874 = load i64, ptr %v12869
  %t12875 = icmp slt i64 %t12874, %t12867
  br i1 %t12875, label %fbody12871, label %fdone12873
fbody12871:
  %t12876 = getelementptr i128, ptr %t12868, i64 %t12874
  %t12877 = load i128, ptr %t12876
  store i128 %t12877, ptr %v12878
  %t12879 = load i128, ptr %v12865
  %t12880 = load i128, ptr %v12878
  %t12882 = call { i128, i1 } @llvm.smul.with.overflow.i128(i128 %t12879, i128 %t12880)
  %t12881 = extractvalue { i128, i1 } %t12882, 0
  %t12883 = extractvalue { i128, i1 } %t12882, 1
  br i1 %t12883, label %szbad12884, label %szok12885
szbad12884:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok12885:
  store i128 %t12881, ptr %v12865
  br label %fstep12872
fstep12872:
  %t12886 = load i64, ptr %v12869
  %t12887 = add i64 %t12886, 1
  store i64 %t12887, ptr %v12869
  br label %fhead12870
fdone12873:
  %t12888 = load i128, ptr %v12865
  ret i128 %t12888
}
define i128 @"nv.wide_min_i128"(%List %a0) {
entry:
  %v12889 = alloca %List
  %v12905 = alloca i128
  %v12909 = alloca i64
  %v12918 = alloca i128
  store %List %a0, ptr %v12889
  br label %start
start:
  %t12891 = load %List, ptr %v12889
  %t12892 = extractvalue %List %t12891, 0
  %t12893 = icmp eq i64 %t12892, 0
  br i1 %t12893, label %then12894, label %else12895
then12894:
  %t12897 = call ptr @__niv_cat(ptr @.s311, ptr @.s2)
  call void @__niv_crash(ptr %t12897)
  unreachable
else12895:
  br label %endif12890
endif12890:
  %t12898 = getelementptr %List, ptr %v12889, i32 0, i32 0
  %t12899 = load i64, ptr %t12898
  %t12900 = call i64 @__niv_idx(i64 %t12899, i64 0, ptr @.s196)
  %t12901 = getelementptr %List, ptr %v12889, i32 0, i32 2
  %t12902 = load ptr, ptr %t12901
  %t12903 = getelementptr i128, ptr %t12902, i64 %t12900
  %t12904 = load i128, ptr %t12903
  store i128 %t12904, ptr %v12905
  %t12906 = load %List, ptr %v12889
  %t12907 = extractvalue %List %t12906, 0
  %t12908 = extractvalue %List %t12906, 2
  store i64 0, ptr %v12909
  br label %fhead12910
fhead12910:
  %t12914 = load i64, ptr %v12909
  %t12915 = icmp slt i64 %t12914, %t12907
  br i1 %t12915, label %fbody12911, label %fdone12913
fbody12911:
  %t12916 = getelementptr i128, ptr %t12908, i64 %t12914
  %t12917 = load i128, ptr %t12916
  store i128 %t12917, ptr %v12918
  %t12920 = load i128, ptr %v12918
  %t12921 = load i128, ptr %v12905
  %t12922 = icmp slt i128 %t12920, %t12921
  br i1 %t12922, label %then12923, label %else12924
then12923:
  %t12925 = load i128, ptr %v12918
  store i128 %t12925, ptr %v12905
  br label %endif12919
else12924:
  br label %endif12919
endif12919:
  br label %fstep12912
fstep12912:
  %t12926 = load i64, ptr %v12909
  %t12927 = add i64 %t12926, 1
  store i64 %t12927, ptr %v12909
  br label %fhead12910
fdone12913:
  %t12928 = load i128, ptr %v12905
  ret i128 %t12928
}
define i128 @"nv.wide_max_i128"(%List %a0) {
entry:
  %v12929 = alloca %List
  %v12945 = alloca i128
  %v12949 = alloca i64
  %v12958 = alloca i128
  store %List %a0, ptr %v12929
  br label %start
start:
  %t12931 = load %List, ptr %v12929
  %t12932 = extractvalue %List %t12931, 0
  %t12933 = icmp eq i64 %t12932, 0
  br i1 %t12933, label %then12934, label %else12935
then12934:
  %t12937 = call ptr @__niv_cat(ptr @.s313, ptr @.s2)
  call void @__niv_crash(ptr %t12937)
  unreachable
else12935:
  br label %endif12930
endif12930:
  %t12938 = getelementptr %List, ptr %v12929, i32 0, i32 0
  %t12939 = load i64, ptr %t12938
  %t12940 = call i64 @__niv_idx(i64 %t12939, i64 0, ptr @.s196)
  %t12941 = getelementptr %List, ptr %v12929, i32 0, i32 2
  %t12942 = load ptr, ptr %t12941
  %t12943 = getelementptr i128, ptr %t12942, i64 %t12940
  %t12944 = load i128, ptr %t12943
  store i128 %t12944, ptr %v12945
  %t12946 = load %List, ptr %v12929
  %t12947 = extractvalue %List %t12946, 0
  %t12948 = extractvalue %List %t12946, 2
  store i64 0, ptr %v12949
  br label %fhead12950
fhead12950:
  %t12954 = load i64, ptr %v12949
  %t12955 = icmp slt i64 %t12954, %t12947
  br i1 %t12955, label %fbody12951, label %fdone12953
fbody12951:
  %t12956 = getelementptr i128, ptr %t12948, i64 %t12954
  %t12957 = load i128, ptr %t12956
  store i128 %t12957, ptr %v12958
  %t12960 = load i128, ptr %v12958
  %t12961 = load i128, ptr %v12945
  %t12962 = icmp sgt i128 %t12960, %t12961
  br i1 %t12962, label %then12963, label %else12964
then12963:
  %t12965 = load i128, ptr %v12958
  store i128 %t12965, ptr %v12945
  br label %endif12959
else12964:
  br label %endif12959
endif12959:
  br label %fstep12952
fstep12952:
  %t12966 = load i64, ptr %v12949
  %t12967 = add i64 %t12966, 1
  store i64 %t12967, ptr %v12949
  br label %fhead12950
fdone12953:
  %t12968 = load i128, ptr %v12945
  ret i128 %t12968
}
define double @"nv.wide_average_i128"(%List %a0) {
entry:
  %v12969 = alloca %List
  %v12979 = alloca double
  %v12983 = alloca i64
  %v12992 = alloca i128
  store %List %a0, ptr %v12969
  br label %start
start:
  %t12971 = load %List, ptr %v12969
  %t12972 = extractvalue %List %t12971, 0
  %t12973 = icmp eq i64 %t12972, 0
  br i1 %t12973, label %then12974, label %else12975
then12974:
  %t12977 = call ptr @__niv_cat(ptr @.s176, ptr @.s2)
  call void @__niv_crash(ptr %t12977)
  unreachable
else12975:
  br label %endif12970
endif12970:
  %t12978 = call double @strtod(ptr @.s73, ptr null)
  store double %t12978, ptr %v12979
  %t12980 = load %List, ptr %v12969
  %t12981 = extractvalue %List %t12980, 0
  %t12982 = extractvalue %List %t12980, 2
  store i64 0, ptr %v12983
  br label %fhead12984
fhead12984:
  %t12988 = load i64, ptr %v12983
  %t12989 = icmp slt i64 %t12988, %t12981
  br i1 %t12989, label %fbody12985, label %fdone12987
fbody12985:
  %t12990 = getelementptr i128, ptr %t12982, i64 %t12988
  %t12991 = load i128, ptr %t12990
  store i128 %t12991, ptr %v12992
  %t12993 = load double, ptr %v12979
  %t12994 = load i128, ptr %v12992
  %t12995 = sitofp i128 %t12994 to double
  %t12996 = fadd double %t12993, %t12995
  store double %t12996, ptr %v12979
  br label %fstep12986
fstep12986:
  %t12997 = load i64, ptr %v12983
  %t12998 = add i64 %t12997, 1
  store i64 %t12998, ptr %v12983
  br label %fhead12984
fdone12987:
  %t12999 = load double, ptr %v12979
  %t13000 = load %List, ptr %v12969
  %t13001 = extractvalue %List %t13000, 0
  %t13002 = sitofp i64 %t13001 to double
  %t13003 = fdiv double %t12999, %t13002
  ret double %t13003
}
define i128 @"nv.wide_sum_u128"(%List %a0) {
entry:
  %v13004 = alloca %List
  %v13009 = alloca i128
  %v13013 = alloca i64
  %v13022 = alloca i128
  store %List %a0, ptr %v13004
  br label %start
start:
  %t13005 = sext i64 0 to i128
  %t13006 = icmp slt i128 %t13005, 0
  br i1 %t13006, label %szbad13007, label %szok13008
szbad13007:
  call void @__niv_crash(ptr @.s319)
  unreachable
szok13008:
  store i128 %t13005, ptr %v13009
  %t13010 = load %List, ptr %v13004
  %t13011 = extractvalue %List %t13010, 0
  %t13012 = extractvalue %List %t13010, 2
  store i64 0, ptr %v13013
  br label %fhead13014
fhead13014:
  %t13018 = load i64, ptr %v13013
  %t13019 = icmp slt i64 %t13018, %t13011
  br i1 %t13019, label %fbody13015, label %fdone13017
fbody13015:
  %t13020 = getelementptr i128, ptr %t13012, i64 %t13018
  %t13021 = load i128, ptr %t13020
  store i128 %t13021, ptr %v13022
  %t13023 = load i128, ptr %v13009
  %t13024 = load i128, ptr %v13022
  %t13026 = call { i128, i1 } @llvm.uadd.with.overflow.i128(i128 %t13023, i128 %t13024)
  %t13025 = extractvalue { i128, i1 } %t13026, 0
  %t13027 = extractvalue { i128, i1 } %t13026, 1
  br i1 %t13027, label %szbad13028, label %szok13029
szbad13028:
  call void @__niv_crash(ptr @.s6)
  unreachable
szok13029:
  store i128 %t13025, ptr %v13009
  br label %fstep13016
fstep13016:
  %t13030 = load i64, ptr %v13013
  %t13031 = add i64 %t13030, 1
  store i64 %t13031, ptr %v13013
  br label %fhead13014
fdone13017:
  %t13032 = load i128, ptr %v13009
  ret i128 %t13032
}
define i128 @"nv.wide_product_u128"(%List %a0) {
entry:
  %v13033 = alloca %List
  %v13038 = alloca i128
  %v13042 = alloca i64
  %v13051 = alloca i128
  store %List %a0, ptr %v13033
  br label %start
start:
  %t13034 = sext i64 1 to i128
  %t13035 = icmp slt i128 %t13034, 0
  br i1 %t13035, label %szbad13036, label %szok13037
szbad13036:
  call void @__niv_crash(ptr @.s319)
  unreachable
szok13037:
  store i128 %t13034, ptr %v13038
  %t13039 = load %List, ptr %v13033
  %t13040 = extractvalue %List %t13039, 0
  %t13041 = extractvalue %List %t13039, 2
  store i64 0, ptr %v13042
  br label %fhead13043
fhead13043:
  %t13047 = load i64, ptr %v13042
  %t13048 = icmp slt i64 %t13047, %t13040
  br i1 %t13048, label %fbody13044, label %fdone13046
fbody13044:
  %t13049 = getelementptr i128, ptr %t13041, i64 %t13047
  %t13050 = load i128, ptr %t13049
  store i128 %t13050, ptr %v13051
  %t13052 = load i128, ptr %v13038
  %t13053 = load i128, ptr %v13051
  %t13055 = call { i128, i1 } @llvm.umul.with.overflow.i128(i128 %t13052, i128 %t13053)
  %t13054 = extractvalue { i128, i1 } %t13055, 0
  %t13056 = extractvalue { i128, i1 } %t13055, 1
  br i1 %t13056, label %szbad13057, label %szok13058
szbad13057:
  call void @__niv_crash(ptr @.s7)
  unreachable
szok13058:
  store i128 %t13054, ptr %v13038
  br label %fstep13045
fstep13045:
  %t13059 = load i64, ptr %v13042
  %t13060 = add i64 %t13059, 1
  store i64 %t13060, ptr %v13042
  br label %fhead13043
fdone13046:
  %t13061 = load i128, ptr %v13038
  ret i128 %t13061
}
define i128 @"nv.wide_min_u128"(%List %a0) {
entry:
  %v13062 = alloca %List
  %v13078 = alloca i128
  %v13082 = alloca i64
  %v13091 = alloca i128
  store %List %a0, ptr %v13062
  br label %start
start:
  %t13064 = load %List, ptr %v13062
  %t13065 = extractvalue %List %t13064, 0
  %t13066 = icmp eq i64 %t13065, 0
  br i1 %t13066, label %then13067, label %else13068
then13067:
  %t13070 = call ptr @__niv_cat(ptr @.s311, ptr @.s2)
  call void @__niv_crash(ptr %t13070)
  unreachable
else13068:
  br label %endif13063
endif13063:
  %t13071 = getelementptr %List, ptr %v13062, i32 0, i32 0
  %t13072 = load i64, ptr %t13071
  %t13073 = call i64 @__niv_idx(i64 %t13072, i64 0, ptr @.s196)
  %t13074 = getelementptr %List, ptr %v13062, i32 0, i32 2
  %t13075 = load ptr, ptr %t13074
  %t13076 = getelementptr i128, ptr %t13075, i64 %t13073
  %t13077 = load i128, ptr %t13076
  store i128 %t13077, ptr %v13078
  %t13079 = load %List, ptr %v13062
  %t13080 = extractvalue %List %t13079, 0
  %t13081 = extractvalue %List %t13079, 2
  store i64 0, ptr %v13082
  br label %fhead13083
fhead13083:
  %t13087 = load i64, ptr %v13082
  %t13088 = icmp slt i64 %t13087, %t13080
  br i1 %t13088, label %fbody13084, label %fdone13086
fbody13084:
  %t13089 = getelementptr i128, ptr %t13081, i64 %t13087
  %t13090 = load i128, ptr %t13089
  store i128 %t13090, ptr %v13091
  %t13093 = load i128, ptr %v13091
  %t13094 = load i128, ptr %v13078
  %t13095 = icmp ult i128 %t13093, %t13094
  br i1 %t13095, label %then13096, label %else13097
then13096:
  %t13098 = load i128, ptr %v13091
  store i128 %t13098, ptr %v13078
  br label %endif13092
else13097:
  br label %endif13092
endif13092:
  br label %fstep13085
fstep13085:
  %t13099 = load i64, ptr %v13082
  %t13100 = add i64 %t13099, 1
  store i64 %t13100, ptr %v13082
  br label %fhead13083
fdone13086:
  %t13101 = load i128, ptr %v13078
  ret i128 %t13101
}
define i128 @"nv.wide_max_u128"(%List %a0) {
entry:
  %v13102 = alloca %List
  %v13118 = alloca i128
  %v13122 = alloca i64
  %v13131 = alloca i128
  store %List %a0, ptr %v13102
  br label %start
start:
  %t13104 = load %List, ptr %v13102
  %t13105 = extractvalue %List %t13104, 0
  %t13106 = icmp eq i64 %t13105, 0
  br i1 %t13106, label %then13107, label %else13108
then13107:
  %t13110 = call ptr @__niv_cat(ptr @.s313, ptr @.s2)
  call void @__niv_crash(ptr %t13110)
  unreachable
else13108:
  br label %endif13103
endif13103:
  %t13111 = getelementptr %List, ptr %v13102, i32 0, i32 0
  %t13112 = load i64, ptr %t13111
  %t13113 = call i64 @__niv_idx(i64 %t13112, i64 0, ptr @.s196)
  %t13114 = getelementptr %List, ptr %v13102, i32 0, i32 2
  %t13115 = load ptr, ptr %t13114
  %t13116 = getelementptr i128, ptr %t13115, i64 %t13113
  %t13117 = load i128, ptr %t13116
  store i128 %t13117, ptr %v13118
  %t13119 = load %List, ptr %v13102
  %t13120 = extractvalue %List %t13119, 0
  %t13121 = extractvalue %List %t13119, 2
  store i64 0, ptr %v13122
  br label %fhead13123
fhead13123:
  %t13127 = load i64, ptr %v13122
  %t13128 = icmp slt i64 %t13127, %t13120
  br i1 %t13128, label %fbody13124, label %fdone13126
fbody13124:
  %t13129 = getelementptr i128, ptr %t13121, i64 %t13127
  %t13130 = load i128, ptr %t13129
  store i128 %t13130, ptr %v13131
  %t13133 = load i128, ptr %v13131
  %t13134 = load i128, ptr %v13118
  %t13135 = icmp ugt i128 %t13133, %t13134
  br i1 %t13135, label %then13136, label %else13137
then13136:
  %t13138 = load i128, ptr %v13131
  store i128 %t13138, ptr %v13118
  br label %endif13132
else13137:
  br label %endif13132
endif13132:
  br label %fstep13125
fstep13125:
  %t13139 = load i64, ptr %v13122
  %t13140 = add i64 %t13139, 1
  store i64 %t13140, ptr %v13122
  br label %fhead13123
fdone13126:
  %t13141 = load i128, ptr %v13118
  ret i128 %t13141
}
define double @"nv.wide_average_u128"(%List %a0) {
entry:
  %v13142 = alloca %List
  %v13152 = alloca double
  %v13156 = alloca i64
  %v13165 = alloca i128
  store %List %a0, ptr %v13142
  br label %start
start:
  %t13144 = load %List, ptr %v13142
  %t13145 = extractvalue %List %t13144, 0
  %t13146 = icmp eq i64 %t13145, 0
  br i1 %t13146, label %then13147, label %else13148
then13147:
  %t13150 = call ptr @__niv_cat(ptr @.s176, ptr @.s2)
  call void @__niv_crash(ptr %t13150)
  unreachable
else13148:
  br label %endif13143
endif13143:
  %t13151 = call double @strtod(ptr @.s73, ptr null)
  store double %t13151, ptr %v13152
  %t13153 = load %List, ptr %v13142
  %t13154 = extractvalue %List %t13153, 0
  %t13155 = extractvalue %List %t13153, 2
  store i64 0, ptr %v13156
  br label %fhead13157
fhead13157:
  %t13161 = load i64, ptr %v13156
  %t13162 = icmp slt i64 %t13161, %t13154
  br i1 %t13162, label %fbody13158, label %fdone13160
fbody13158:
  %t13163 = getelementptr i128, ptr %t13155, i64 %t13161
  %t13164 = load i128, ptr %t13163
  store i128 %t13164, ptr %v13165
  %t13166 = load double, ptr %v13152
  %t13167 = load i128, ptr %v13165
  %t13168 = uitofp i128 %t13167 to double
  %t13169 = fadd double %t13166, %t13168
  store double %t13169, ptr %v13152
  br label %fstep13159
fstep13159:
  %t13170 = load i64, ptr %v13156
  %t13171 = add i64 %t13170, 1
  store i64 %t13171, ptr %v13156
  br label %fhead13157
fdone13160:
  %t13172 = load double, ptr %v13152
  %t13173 = load %List, ptr %v13142
  %t13174 = extractvalue %List %t13173, 0
  %t13175 = sitofp i64 %t13174 to double
  %t13176 = fdiv double %t13172, %t13175
  ret double %t13176
}
define i32 @main(i32 %argc, ptr %argv) {
entry:
  store i32 %argc, ptr @nv.argc
  store ptr %argv, ptr @nv.argv
  call void @nv_gc_init(ptr %argv)
  br label %start
start:
  call void @"nv.used"(i64 2)
  ret i32 0
}
define %List @"clone.List_of_Int"(%List %v) {
entry:
  %len = extractvalue %List %v, 0
  %src = extractvalue %List %v, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (i64, ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  call ptr @memcpy(ptr %dst, ptr %src, i64 %bytes)
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  ret %List %r2
}
define i1 @"has.String"(%List %v, ptr %x) {
entry:
  %len = extractvalue %List %v, 0
  %data = extractvalue %List %v, 2
  br label %head
head:
  %i = phi i64 [0, %entry], [%i2, %next]
  %c = icmp slt i64 %i, %len
  br i1 %c, label %body, label %no
body:
  %p = getelementptr ptr, ptr %data, i64 %i
  %y = load ptr, ptr %p
  %cm = call i32 @strcmp(ptr %y, ptr %x)
  %eq = icmp eq i32 %cm, 0
  br i1 %eq, label %yes, label %next
next:
  %i2 = add i64 %i, 1
  br label %head
yes:
  ret i1 true
no:
  ret i1 false
}
define %List @"clone.List_of_String"(%List %v) {
entry:
  %len = extractvalue %List %v, 0
  %src = extractvalue %List %v, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  call ptr @memcpy(ptr %dst, ptr %src, i64 %bytes)
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  ret %List %r2
}
define %List @"ltool.reversed.List_of_String"(%List %l) {
entry:
  %len = extractvalue %List %l, 0
  %src = extractvalue %List %l, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  br label %h
h:
  %i = phi i64 [0, %entry], [%i2, %body]
  %c = icmp slt i64 %i, %len
  br i1 %c, label %body, label %done
body:
  %j = sub i64 %len, %i
  %j1 = sub i64 %j, 1
  %sp = getelementptr ptr, ptr %src, i64 %j1
  %x = load ptr, ptr %sp
  %dp = getelementptr ptr, ptr %dst, i64 %i
  store ptr %x, ptr %dp
  %i2 = add i64 %i, 1
  br label %h
done:
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  ret %List %r2
}
define ptr @"join.String"(%List %v, ptr %sep) {
entry:
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  %len = extractvalue %List %v, 0
  %data = extractvalue %List %v, 2
  br label %head
head:
  %i = phi i64 [0, %entry], [%i2, %cont]
  %c = icmp slt i64 %i, %len
  br i1 %c, label %body, label %done
body:
  %first = icmp eq i64 %i, 0
  br i1 %first, label %nosep, label %sepl
sepl:
  call void @__niv_sb_add(ptr %sb, ptr %sep)
  br label %nosep
nosep:
  %p = getelementptr ptr, ptr %data, i64 %i
  %x = load ptr, ptr %p
  call void @__niv_sb_add(ptr %sb, ptr %x)
  br label %cont
cont:
  %i2 = add i64 %i, 1
  br label %head
done:
  %r = load ptr, ptr %sb
  ret ptr %r
}
define %List @"clone.List_of_Json"(%List %v) {
entry:
  %len = extractvalue %List %v, 0
  %src = extractvalue %List %v, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (%"S.Json", ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  call ptr @memcpy(ptr %dst, ptr %src, i64 %bytes)
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  ret %List %r2
}
define %List @"clone.List_of_RN"(%List %v) {
entry:
  %len = extractvalue %List %v, 0
  %src = extractvalue %List %v, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (%"S.RN", ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  call ptr @memcpy(ptr %dst, ptr %src, i64 %bytes)
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  ret %List %r2
}
define %"S.Prog" @"clone.Prog"(%"S.Prog" %v) {
entry:
  %t9327 = extractvalue %"S.Prog" %v, 0
  %t9328 = call %List @"clone.List_of_Int"(%List %t9327)
  %t9329 = insertvalue %"S.Prog" %v, %List %t9328, 0
  %t9330 = extractvalue %"S.Prog" %v, 1
  %t9331 = call %List @"clone.List_of_Int"(%List %t9330)
  %t9332 = insertvalue %"S.Prog" %t9329, %List %t9331, 1
  %t9333 = extractvalue %"S.Prog" %v, 2
  %t9334 = call %List @"clone.List_of_Int"(%List %t9333)
  %t9335 = insertvalue %"S.Prog" %t9332, %List %t9334, 2
  %t9336 = extractvalue %"S.Prog" %v, 3
  %t9337 = call %List @"clone.List_of_Int"(%List %t9336)
  %t9338 = insertvalue %"S.Prog" %t9335, %List %t9337, 3
  %t9339 = extractvalue %"S.Prog" %v, 4
  %t9340 = call %List @"clone.List_of_Int"(%List %t9339)
  %t9341 = insertvalue %"S.Prog" %t9338, %List %t9340, 4
  ret %"S.Prog" %t9341
}
define %List @"clone.List_of_List_of_Int"(%List %v) {
entry:
  %len = extractvalue %List %v, 0
  %src = extractvalue %List %v, 2
  %bytes = mul i64 %len, ptrtoint (ptr getelementptr (%List, ptr null, i32 1) to i64)
  %b1 = add i64 %bytes, 1
  %dst = call ptr @nv_gc_malloc(i64 %b1)
  call ptr @memcpy(ptr %dst, ptr %src, i64 %bytes)
  %r0 = insertvalue %List undef, i64 %len, 0
  %r1 = insertvalue %List %r0, i64 %len, 1
  %r2 = insertvalue %List %r1, ptr %dst, 2
  br label %head
head:
  %i = phi i64 [0, %entry], [%i2, %body]
  %c = icmp slt i64 %i, %len
  br i1 %c, label %body, label %done
body:
  %p = getelementptr %List, ptr %dst, i64 %i
  %x = load %List, ptr %p
  %y = call %List @"clone.List_of_Int"(%List %x)
  store %List %y, ptr %p
  %i2 = add i64 %i, 1
  br label %head
done:
  ret %List %r2
}
define i64 @"mlb.String"(ptr %mp, ptr %key) {
entry:
  %len = load i64, ptr %mp
  %dp = getelementptr %List, ptr %mp, i32 0, i32 2
  %data = load ptr, ptr %dp
  br label %head
head:
  %lo = phi i64 [0, %entry], [%lo2, %body]
  %hi = phi i64 [%len, %entry], [%hi2, %body]
  %c = icmp slt i64 %lo, %hi
  br i1 %c, label %body, label %done
body:
  %sum = add i64 %lo, %hi
  %mid = lshr i64 %sum, 1
  %p = getelementptr ptr, ptr %data, i64 %mid
  %x = load ptr, ptr %p
  %t11182 = call i32 @strcmp(ptr %x, ptr %key)
  %t11181 = icmp slt i32 %t11182, 0
  %m1 = add i64 %mid, 1
  %lo2 = select i1 %t11181, i64 %m1, i64 %lo
  %hi2 = select i1 %t11181, i64 %hi, i64 %mid
  br label %head
done:
  ret i64 %lo
}
define ptr @"mslot.String.String"(ptr %mp, ptr %key, ptr %what, i1 %ins) {
entry:
  %i = call i64 @"mlb.String"(ptr %mp, ptr %key)
  %len = load i64, ptr %mp
  %inr = icmp slt i64 %i, %len
  br i1 %inr, label %chk, label %miss
chk:
  %kdp = getelementptr %List, ptr %mp, i32 0, i32 2
  %kd = load ptr, ptr %kdp
  %kp = getelementptr ptr, ptr %kd, i64 %i
  %kx = load ptr, ptr %kp
  %t11184 = call i32 @strcmp(ptr %kx, ptr %key)
  %t11183 = icmp eq i32 %t11184, 0
  br i1 %t11183, label %hit, label %miss
hit:
  %vl = getelementptr { %List, %List }, ptr %mp, i32 0, i32 1
  %vdp = getelementptr %List, ptr %vl, i32 0, i32 2
  %vd = load ptr, ptr %vdp
  %vp = getelementptr ptr, ptr %vd, i64 %i
  ret ptr %vp
miss:
  br i1 %ins, label %add, label %crash
crash:
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  call void @__niv_sb_add(ptr %sb, ptr %what)
  call void @__niv_sb_add(ptr %sb, ptr @.s277)
  call void @__niv_sb_quote(ptr %sb, ptr %key)
  %msg = load ptr, ptr %sb
  call void @__niv_crash(ptr %msg)
  unreachable
add:
  %kt = alloca ptr
  store ptr %key, ptr %kt
  call void @__niv_push(ptr %mp, ptr %kt, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %vl2 = getelementptr { %List, %List }, ptr %mp, i32 0, i32 1
  %vt = alloca ptr
  store ptr zeroinitializer, ptr %vt
  call void @__niv_push(ptr %vl2, ptr %vt, i64 ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64))
  %i1 = add i64 %i, 1
  %cnt = sub i64 %len, %i
  %kdp2 = getelementptr %List, ptr %mp, i32 0, i32 2
  %kd2 = load ptr, ptr %kdp2
  %ksrc = getelementptr ptr, ptr %kd2, i64 %i
  %kdst = getelementptr ptr, ptr %kd2, i64 %i1
  %kb = mul i64 %cnt, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  call ptr @memmove(ptr %kdst, ptr %ksrc, i64 %kb)
  store ptr %key, ptr %ksrc
  %vdp2 = getelementptr %List, ptr %vl2, i32 0, i32 2
  %vd2 = load ptr, ptr %vdp2
  %vsrc = getelementptr ptr, ptr %vd2, i64 %i
  %vdst = getelementptr ptr, ptr %vd2, i64 %i1
  %vb = mul i64 %cnt, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  call ptr @memmove(ptr %vdst, ptr %vsrc, i64 %vb)
  store ptr zeroinitializer, ptr %vsrc
  ret ptr %vsrc
}
define { %List, %List } @"clone.Map_of_String_to_String"({ %List, %List } %v) {
entry:
  %a = extractvalue { %List, %List } %v, 0
  %b = extractvalue { %List, %List } %v, 1
  %a2 = call %List @"clone.List_of_String"(%List %a)
  %b2 = call %List @"clone.List_of_String"(%List %b)
  %r0 = insertvalue { %List, %List } undef, %List %a2, 0
  %r1 = insertvalue { %List, %List } %r0, %List %b2, 1
  ret { %List, %List } %r1
}
define { i8, ptr, ptr } @"nv.fread"(ptr %p) {
entry:
  %f = call ptr @fopen(ptr %p, ptr @.s299)
  %bad = icmp eq ptr %f, null
  br i1 %bad, label %fail, label %ok
fail:
  %ex = call i32 @access(ptr %p, i32 0)
  %nx = icmp ne i32 %ex, 0
  %why = select i1 %nx, ptr @.s300, ptr @.s301
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  call void @__niv_sb_add(ptr %sb, ptr @.s302)
  call void @__niv_sb_add(ptr %sb, ptr %p)
  call void @__niv_sb_add(ptr %sb, ptr @.s303)
  call void @__niv_sb_add(ptr %sb, ptr %why)
  %msg = load ptr, ptr %sb
  %f0 = insertvalue { i8, ptr, ptr } zeroinitializer, ptr %msg, 2
  ret { i8, ptr, ptr } %f0
ok:
  call i32 @fseek(ptr %f, i64 0, i32 2)
  %n = call i64 @ftell(ptr %f)
  call i32 @fseek(ptr %f, i64 0, i32 0)
  %n1 = add i64 %n, 1
  %buf = call ptr @nv_gc_malloc(i64 %n1)
  %got = call i64 @fread(ptr %buf, i64 1, i64 %n, ptr %f)
  %end = getelementptr i8, ptr %buf, i64 %got
  store i8 0, ptr %end
  call i32 @fclose(ptr %f)
  %r0 = insertvalue { i8, ptr, ptr } zeroinitializer, i8 1, 0
  %r1 = insertvalue { i8, ptr, ptr } %r0, ptr %buf, 1
  ret { i8, ptr, ptr } %r1
}
define { i8, i1, ptr } @"nv.fwrite_wb"(ptr %p, ptr %t) {
entry:
  %f = call ptr @fopen(ptr %p, ptr @.s305)
  %bad = icmp eq ptr %f, null
  br i1 %bad, label %fail, label %ok
fail:
  %ex = call i32 @access(ptr %p, i32 0)
  %nx = icmp ne i32 %ex, 0
  %why = select i1 %nx, ptr @.s300, ptr @.s301
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  call void @__niv_sb_add(ptr %sb, ptr @.s306)
  call void @__niv_sb_add(ptr %sb, ptr %p)
  call void @__niv_sb_add(ptr %sb, ptr @.s303)
  call void @__niv_sb_add(ptr %sb, ptr %why)
  %msg = load ptr, ptr %sb
  %f0 = insertvalue { i8, i1, ptr } zeroinitializer, ptr %msg, 2
  ret { i8, i1, ptr } %f0
ok:
  %n = call i64 @strlen(ptr %t)
  call i64 @fwrite(ptr %t, i64 1, i64 %n, ptr %f)
  call i32 @fclose(ptr %f)
  %r0 = insertvalue { i8, i1, ptr } zeroinitializer, i8 1, 0
  %r1 = insertvalue { i8, i1, ptr } %r0, i1 true, 1
  ret { i8, i1, ptr } %r1
}
define { i8, i1, ptr } @"nv.fstat_move"(ptr %p, i32 %st) {
entry:
  %ok = icmp eq i32 %st, 0
  br i1 %ok, label %good, label %fail
good:
  %r0 = insertvalue { i8, i1, ptr } zeroinitializer, i8 1, 0
  %r1 = insertvalue { i8, i1, ptr } %r0, i1 true, 1
  ret { i8, i1, ptr } %r1
fail:
  %ex = call i32 @access(ptr %p, i32 0)
  %nx = icmp ne i32 %ex, 0
  %why = select i1 %nx, ptr @.s300, ptr @.s301
  %sb = alloca %SB
  call void @__niv_sb_init(ptr %sb)
  call void @__niv_sb_add(ptr %sb, ptr @.s307)
  call void @__niv_sb_add(ptr %sb, ptr %p)
  call void @__niv_sb_add(ptr %sb, ptr @.s303)
  call void @__niv_sb_add(ptr %sb, ptr %why)
  %msg = load ptr, ptr %sb
  %f0 = insertvalue { i8, i1, ptr } zeroinitializer, ptr %msg, 2
  ret { i8, i1, ptr } %f0
}
define i1 @"mhas.String"(ptr %mp, ptr %key) {
entry:
  %i = call i64 @"mlb.String"(ptr %mp, ptr %key)
  %len = load i64, ptr %mp
  %inr = icmp slt i64 %i, %len
  br i1 %inr, label %chk, label %miss
chk:
  %kdp = getelementptr %List, ptr %mp, i32 0, i32 2
  %kd = load ptr, ptr %kdp
  %kp = getelementptr ptr, ptr %kd, i64 %i
  %kx = load ptr, ptr %kp
  %t12205 = call i32 @strcmp(ptr %kx, ptr %key)
  %t12204 = icmp eq i32 %t12205, 0
  ret i1 %t12204
miss:
  ret i1 false
}
define { i8, ptr } @"mget.String.String"(ptr %mp, ptr %key, i1 %take) {
entry:
  %i = call i64 @"mlb.String"(ptr %mp, ptr %key)
  %len = load i64, ptr %mp
  %inr = icmp slt i64 %i, %len
  br i1 %inr, label %chk, label %miss
chk:
  %kdp = getelementptr %List, ptr %mp, i32 0, i32 2
  %kd = load ptr, ptr %kdp
  %kp = getelementptr ptr, ptr %kd, i64 %i
  %kx = load ptr, ptr %kp
  %t12232 = call i32 @strcmp(ptr %kx, ptr %key)
  %t12231 = icmp eq i32 %t12232, 0
  br i1 %t12231, label %hit, label %miss
hit:
  %vl = getelementptr { %List, %List }, ptr %mp, i32 0, i32 1
  %vdp = getelementptr %List, ptr %vl, i32 0, i32 2
  %vd = load ptr, ptr %vdp
  %vp = getelementptr ptr, ptr %vd, i64 %i
  %x = load ptr, ptr %vp
  %o0 = insertvalue { i8, ptr } undef, i8 1, 0
  %o1 = insertvalue { i8, ptr } %o0, ptr %x, 1
  br i1 %take, label %rm, label %fin
rm:
  %i1 = add i64 %i, 1
  %cnt = sub i64 %len, %i1
  %nl = sub i64 %len, 1
  %ksrc = getelementptr ptr, ptr %kd, i64 %i1
  %kdst = getelementptr ptr, ptr %kd, i64 %i
  %kb = mul i64 %cnt, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  call ptr @memmove(ptr %kdst, ptr %ksrc, i64 %kb)
  store i64 %nl, ptr %mp
  %vsrc = getelementptr ptr, ptr %vd, i64 %i1
  %vdst = getelementptr ptr, ptr %vd, i64 %i
  %vb = mul i64 %cnt, ptrtoint (ptr getelementptr (ptr, ptr null, i32 1) to i64)
  call ptr @memmove(ptr %vdst, ptr %vsrc, i64 %vb)
  store i64 %nl, ptr %vl
  br label %fin
fin:
  ret { i8, ptr } %o1
miss:
  ret { i8, ptr } zeroinitializer
}
@nv.argc = global i32 0
@nv.argv = global ptr null

; ---- nvnet (source: runtime/nvnet.c)

@nv_nerr = internal global [600 x i8] zeroinitializer, align 16
@.nvnet.str = private constant [19 x i8] c"cannot connect to \00", align 1
@.nvnet.str.1 = private constant [3 x i8] c": \00", align 1
@.nvnet.str.2 = private constant [21 x i8] c"cannot make a socket\00", align 1
@.nvnet.str.3 = private constant [16 x i8] c"cannot send to \00", align 1
@.nvnet.str.4 = private constant [28 x i8] c": Broken pipe (os error 32)\00", align 1
@.nvnet.str.5 = private constant [23 x i8] c"cannot listen on port \00", align 1
@.nvnet.str.6 = private constant [32 x i8] c"Permission denied (os error 13)\00", align 1
@.nvnet.str.7 = private constant [34 x i8] c"Address already in use (os error \00", align 1
@.nvnet.str.9 = private constant [23 x i8] c"cannot accept a client\00", align 1
@.nvnet.str.10 = private constant [1 x i8] zeroinitializer, align 1
@.nvnet.str.12 = private constant [18 x i8] c" HTTP/1.1\0D\0AHost: \00", align 1
@.nvnet.str.13 = private constant [52 x i8] c"\0D\0AUser-Agent: niv\0D\0AAccept: */*\0D\0AConnection: close\0D\0A\00", align 1
@.nvnet.str.14 = private constant [58 x i8] c"Content-Type: text/plain; charset=utf-8\0D\0AContent-Length: \00", align 1
@.nvnet.str.16 = private constant [53 x i8] c"the server answered in a way Niv does not understand\00", align 1
@nv_hcode = internal global i64 0, align 8
@nv_hstat = internal global ptr null, align 8
@.nvnet.str.17 = private constant [14 x i8] c"with an error\00", align 1
@nv_hloc = internal global ptr null, align 8
@.nvnet.str.18 = private constant [9 x i8] c"location\00", align 1
@.nvnet.str.19 = private constant [18 x i8] c"transfer-encoding\00", align 1
@.nvnet.str.20 = private constant [8 x i8] c"chunked\00", align 1
@nv_hbody = internal global ptr null, align 8
@.nvnet.str.21 = private constant [5 x i8] c"curl\00", align 1
@.nvnet.str.22 = private constant [4 x i8] c"-sS\00", align 1
@.nvnet.str.23 = private constant [3 x i8] c"-f\00", align 1
@.nvnet.str.24 = private constant [3 x i8] c"-L\00", align 1
@.nvnet.str.25 = private constant [3 x i8] c"-X\00", align 1
@.nvnet.str.26 = private constant [3 x i8] c"-d\00", align 1
@.nvnet.str.27 = private constant [10 x i8] c"localhost\00", align 1
@.nvnet.str.28 = private constant [10 x i8] c"127.0.0.1\00", align 1
@.nvnet.str.29 = private constant [45 x i8] c"nodename nor servname provided, or not known\00", align 1
@.nvnet.str.30 = private constant [64 x i8] c"failed to lookup address information: Name or service not known\00", align 1
@.nvnet.str.31 = private constant [49 x i8] c"failed to lookup address information: no address\00", align 1
@.nvnet.str.32 = private constant [30 x i8] c"Connection refused (os error \00", align 1
@.nvnet.str.33 = private constant [23 x i8] c"invalid socket address\00", align 1
@.nvnet.str.34 = private constant [19 x i8] c"invalid port value\00", align 1
@nv_ismac = internal global i32 -1, align 4

; Function Attrs: memory(none)
define ptr @nv_net_err() {
 ret ptr @nv_nerr
}

; Function Attrs: 
define i64 @nv_net_connect_hp(ptr %0, i64 %1, ptr %2) {
 %4 = alloca [2048 x i8], align 16
 %5 = alloca [2048 x i8], align 16
 %6 = alloca [2 x i64], align 16
 %7 = alloca [24 x i8], align 16
 %8 = alloca [2048 x i8], align 16
 %9 = alloca [2048 x i8], align 16
 %10 = alloca [2048 x i8], align 16
 %11 = alloca [300 x i8], align 16
 %12 = alloca [4 x i8], align 4
 %13 = alloca [16 x i8], align 16
 store i8 0, ptr @nv_nerr, align 16
 call void @llvm.lifetime.start.p0(i64 16, ptr %13)
 %14 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %15 = add i64 %14, -582
 %16 = icmp ult i64 %15, -600
 br i1 %16, label %19, label %17

17: ; preds = %3
 %18 = getelementptr inbounds i8, ptr @nv_nerr, i64 %14
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(19) %18, ptr align 1 dereferenceable(19) @.nvnet.str, i64 19, i1 false)
 br label %19

19: ; preds = %3, %17
 %20 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %21 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %22 = add i64 %21, %20
 %23 = icmp ugt i64 %22, 599
 br i1 %23, label %27, label %24

24: ; preds = %19
 %25 = getelementptr inbounds i8, ptr @nv_nerr, i64 %20
 %26 = add i64 %21, 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %25, ptr align 1 %2, i64 %26, i1 false)
 br label %27

27: ; preds = %19, %24
 %28 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %29 = add i64 %28, -598
 %30 = icmp ult i64 %29, -600
 br i1 %30, label %33, label %31

31: ; preds = %27
 %32 = getelementptr inbounds i8, ptr @nv_nerr, i64 %28
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(3) %32, ptr align 1 dereferenceable(3) @.nvnet.str.1, i64 3, i1 false)
 br label %33

33: ; preds = %27, %31
 %34 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 call void @llvm.memset.p0.i64(ptr align 16 dereferenceable(16) %13, i8 0, i64 16, i1 false)
 %35 = load i32, ptr @nv_ismac, align 4
 %36 = icmp slt i32 %35, 0
 br i1 %36, label %37, label %42

37: ; preds = %33
 call void @llvm.lifetime.start.p0(i64 2048, ptr %10)
 %38 = call i32 @uname(ptr %10)
 %39 = load i8, ptr %10, align 16
 %40 = icmp eq i8 %39, 68
 %41 = zext i1 %40 to i32
 store i32 %41, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %10)
 br label %42

42: ; preds = %37, %33
 %43 = load i32, ptr @nv_ismac, align 4
 %44 = icmp eq i32 %43, 0
 br i1 %44, label %47, label %45

45: ; preds = %42
 store i8 16, ptr %13, align 16
 %46 = getelementptr inbounds i8, ptr %13, i64 1
 store i8 2, ptr %46, align 1
 br label %48

47: ; preds = %42
 store i8 2, ptr %13, align 16
 br label %48

48: ; preds = %47, %45
 %49 = lshr i64 %1, 8
 %50 = trunc i64 %49 to i8
 %51 = getelementptr inbounds i8, ptr %13, i64 2
 store i8 %50, ptr %51, align 2
 %52 = trunc i64 %1 to i8
 %53 = getelementptr inbounds i8, ptr %13, i64 3
 store i8 %52, ptr %53, align 1
 call void @llvm.lifetime.start.p0(i64 300, ptr %11)
 %54 = tail call i64 @llvm.umin.i64(i64 %34, i64 299)
 call void @llvm.memcpy.p0.p0.i64(ptr align 16 %11, ptr align 1 %0, i64 %54, i1 false)
 %55 = getelementptr inbounds [300 x i8], ptr %11, i64 0, i64 %54
 store i8 0, ptr %55, align 1
 %56 = icmp eq i64 %34, 9
 br i1 %56, label %57, label %61

57: ; preds = %48
 %58 = call i32 @bcmp(ptr dereferenceable(9) %11, ptr dereferenceable(9) @.nvnet.str.27, i64 9)
 %59 = icmp eq i32 %58, 0
 br i1 %59, label %60, label %61

60: ; preds = %57
 call void @llvm.memcpy.p0.p0.i64(ptr align 16 dereferenceable(10) %11, ptr align 1 dereferenceable(10) @.nvnet.str.28, i64 10, i1 false)
 br label %61

61: ; preds = %60, %57, %48
 call void @llvm.lifetime.start.p0(i64 4, ptr %12)
 %62 = call i64 @strlen(ptr dereferenceable(1) %11)
 br label %63

63: ; preds = %91, %61
 %64 = phi i32 [ 0, %61 ], [ %96, %91 ]
 %65 = phi i64 [ 0, %61 ], [ %97, %91 ]
 %66 = phi i32 [ 1, %61 ], [ %94, %91 ]
 %67 = phi i32 [ 0, %61 ], [ %93, %91 ]
 %68 = phi i64 [ 0, %61 ], [ %92, %91 ]
 %69 = getelementptr inbounds [300 x i8], ptr %11, i64 0, i64 %65
 %70 = load i8, ptr %69, align 1
 %71 = add i8 %70, -48
 %72 = icmp ult i8 %71, 10
 br i1 %72, label %73, label %81

73: ; preds = %63
 %74 = mul i64 %68, 10
 %75 = and i8 %70, 15
 %76 = zext nneg i8 %75 to i64
 %77 = add i64 %74, %76
 %78 = add i32 %67, 1
 %79 = icmp sgt i64 %77, 255
 %80 = select i1 %79, i32 0, i32 %66
 br label %91

81: ; preds = %63
 switch i8 %70, label %91 [
 i8 46, label %82
 i8 0, label %82
 ]

82: ; preds = %81, %81
 %83 = icmp eq i32 %67, 0
 %84 = icmp sgt i32 %64, 3
 %85 = select i1 %83, i1 true, i1 %84
 br i1 %85, label %91, label %86

86: ; preds = %82
 %87 = trunc i64 %68 to i8
 %88 = add i32 %64, 1
 %89 = sext i32 %64 to i64
 %90 = getelementptr inbounds [4 x i8], ptr %12, i64 0, i64 %89
 store i8 %87, ptr %90, align 1
 br label %91

91: ; preds = %86, %82, %81, %73
 %92 = phi i64 [ %68, %82 ], [ %68, %81 ], [ 0, %86 ], [ %77, %73 ]
 %93 = phi i32 [ %67, %82 ], [ %67, %81 ], [ 0, %86 ], [ %78, %73 ]
 %94 = phi i32 [ 0, %82 ], [ 0, %81 ], [ %66, %86 ], [ %80, %73 ]
 %95 = phi i1 [ true, %82 ], [ true, %81 ], [ false, %86 ], [ false, %73 ]
 %96 = phi i32 [ %64, %82 ], [ %64, %81 ], [ %88, %86 ], [ %64, %73 ]
 %97 = add i64 %65, 1
 %98 = icmp ugt i64 %97, %62
 %99 = select i1 %95, i1 true, i1 %98
 br i1 %99, label %100, label %63

100: ; preds = %91
 %101 = icmp ne i32 %94, 0
 %102 = icmp eq i32 %96, 4
 %103 = select i1 %101, i1 %102, i1 false
 br i1 %103, label %104, label %107

104: ; preds = %100
 %105 = getelementptr inbounds i8, ptr %13, i64 4
 %106 = load i32, ptr %12, align 4
 store i32 %106, ptr %105, align 4
 br label %146

107: ; preds = %100
 %108 = call ptr @gethostbyname(ptr %11)
 %109 = icmp eq ptr %108, null
 br i1 %109, label %110, label %129

110: ; preds = %107
 %111 = load i32, ptr @nv_ismac, align 4
 %112 = icmp slt i32 %111, 0
 br i1 %112, label %113, label %118

113: ; preds = %110
 call void @llvm.lifetime.start.p0(i64 2048, ptr %9)
 %114 = call i32 @uname(ptr %9)
 %115 = load i8, ptr %9, align 16
 %116 = icmp eq i8 %115, 68
 %117 = zext i1 %116 to i32
 store i32 %117, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %9)
 br label %118

118: ; preds = %113, %110
 %119 = load i32, ptr @nv_ismac, align 4
 %120 = icmp eq i32 %119, 0
 %121 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %122 = select i1 %120, i64 63, i64 44
 %123 = add i64 %122, %121
 %124 = icmp ugt i64 %123, 599
 br i1 %124, label %145, label %125

125: ; preds = %118
 %126 = select i1 %120, ptr @.nvnet.str.30, ptr @.nvnet.str.29
 %127 = getelementptr inbounds i8, ptr @nv_nerr, i64 %121
 %128 = add i64 %122, 1
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(1) %127, ptr align 1 dereferenceable(1) %126, i64 %128, i1 false)
 br label %145

129: ; preds = %107
 %130 = getelementptr inbounds i8, ptr %108, i64 24
 %131 = load ptr, ptr %130, align 8
 %132 = icmp eq ptr %131, null
 br i1 %132, label %136, label %133

133: ; preds = %129
 %134 = load ptr, ptr %131, align 8
 %135 = icmp eq ptr %134, null
 br i1 %135, label %136, label %142

136: ; preds = %133, %129
 %137 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %138 = add i64 %137, -552
 %139 = icmp ult i64 %138, -600
 br i1 %139, label %145, label %140

140: ; preds = %136
 %141 = getelementptr inbounds i8, ptr @nv_nerr, i64 %137
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(49) %141, ptr align 1 dereferenceable(49) @.nvnet.str.31, i64 49, i1 false)
 br label %145

142: ; preds = %133
 %143 = getelementptr inbounds i8, ptr %13, i64 4
 %144 = load i32, ptr %134, align 1
 store i32 %144, ptr %143, align 4
 br label %146

145: ; preds = %118, %125, %136, %140
 call void @llvm.lifetime.end.p0(i64 4, ptr %12)
 call void @llvm.lifetime.end.p0(i64 300, ptr %11)
 br label %230

146: ; preds = %142, %104
 call void @llvm.lifetime.end.p0(i64 4, ptr %12)
 call void @llvm.lifetime.end.p0(i64 300, ptr %11)
 %147 = call i32 @socket(i32 2, i32 1, i32 0)
 %148 = icmp slt i32 %147, 0
 br i1 %148, label %149, label %155

149: ; preds = %146
 %150 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %151 = add i64 %150, -580
 %152 = icmp ult i64 %151, -600
 br i1 %152, label %230, label %153

153: ; preds = %149
 %154 = getelementptr inbounds i8, ptr @nv_nerr, i64 %150
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(21) %154, ptr align 1 dereferenceable(21) @.nvnet.str.2, i64 21, i1 false)
 br label %230

155: ; preds = %146
 %156 = call i32 @connect(i32 %147, ptr %13, i32 16)
 %157 = icmp slt i32 %156, 0
 br i1 %157, label %158, label %205

158: ; preds = %155
 %159 = call i32 @close(i32 %147)
 %160 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %161 = add i64 %160, -571
 %162 = icmp ult i64 %161, -600
 br i1 %162, label %165, label %163

163: ; preds = %158
 %164 = getelementptr inbounds i8, ptr @nv_nerr, i64 %160
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(30) %164, ptr align 1 dereferenceable(30) @.nvnet.str.32, i64 30, i1 false)
 br label %165

165: ; preds = %163, %158
 %166 = load i32, ptr @nv_ismac, align 4
 %167 = icmp slt i32 %166, 0
 br i1 %167, label %168, label %173

168: ; preds = %165
 call void @llvm.lifetime.start.p0(i64 2048, ptr %8)
 %169 = call i32 @uname(ptr %8)
 %170 = load i8, ptr %8, align 16
 %171 = icmp eq i8 %170, 68
 %172 = zext i1 %171 to i32
 store i32 %172, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %8)
 br label %173

173: ; preds = %168, %165
 %174 = load i32, ptr @nv_ismac, align 4
 %175 = icmp eq i32 %174, 0
 %176 = select i1 %175, i64 111, i64 61
 call void @llvm.lifetime.start.p0(i64 24, ptr %7)
 %177 = getelementptr inbounds [24 x i8], ptr %7, i64 0, i64 23
 store i8 0, ptr %177, align 1
 br label %178

178: ; preds = %178, %173
 %179 = phi i64 [ 23, %173 ], [ %184, %178 ]
 %180 = phi i64 [ %176, %173 ], [ %186, %178 ]
 %181 = urem i64 %180, 10
 %182 = trunc i64 %181 to i8
 %183 = or disjoint i8 %182, 48
 %184 = add i64 %179, -1
 %185 = getelementptr inbounds [24 x i8], ptr %7, i64 0, i64 %184
 store i8 %183, ptr %185, align 1
 %186 = udiv i64 %180, 10
 %187 = icmp ult i64 %180, 10
 br i1 %187, label %188, label %178

188: ; preds = %178
 %189 = shl i64 %184, 32
 %190 = ashr exact i64 %189, 32
 %191 = getelementptr inbounds i8, ptr %7, i64 %190
 %192 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %193 = call i64 @strlen(ptr dereferenceable(1) %191)
 %194 = add i64 %193, %192
 %195 = icmp ugt i64 %194, 599
 br i1 %195, label %199, label %196

196: ; preds = %188
 %197 = getelementptr inbounds i8, ptr @nv_nerr, i64 %192
 %198 = add i64 %193, 1
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %197, ptr align 1 %191, i64 %198, i1 false)
 br label %199

199: ; preds = %196, %188
 call void @llvm.lifetime.end.p0(i64 24, ptr %7)
 %200 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %201 = add i64 %200, -599
 %202 = icmp ult i64 %201, -600
 br i1 %202, label %230, label %203

203: ; preds = %199
 %204 = getelementptr inbounds i8, ptr @nv_nerr, i64 %200
 store i16 41, ptr %204, align 1
 br label %230

205: ; preds = %155
 call void @llvm.lifetime.start.p0(i64 16, ptr %6)
 store i64 20, ptr %6, align 16
 %206 = getelementptr inbounds [2 x i64], ptr %6, i64 0, i64 1
 store i64 0, ptr %206, align 8
 %207 = load i32, ptr @nv_ismac, align 4
 %208 = icmp slt i32 %207, 0
 br i1 %208, label %209, label %214

209: ; preds = %205
 call void @llvm.lifetime.start.p0(i64 2048, ptr %5)
 %210 = call i32 @uname(ptr %5)
 %211 = load i8, ptr %5, align 16
 %212 = icmp eq i8 %211, 68
 %213 = zext i1 %212 to i32
 store i32 %213, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %5)
 br label %214

214: ; preds = %209, %205
 %215 = load i32, ptr @nv_ismac, align 4
 %216 = icmp slt i32 %215, 0
 br i1 %216, label %217, label %222

217: ; preds = %214
 call void @llvm.lifetime.start.p0(i64 2048, ptr %4)
 %218 = call i32 @uname(ptr %4)
 %219 = load i8, ptr %4, align 16
 %220 = icmp eq i8 %219, 68
 %221 = zext i1 %220 to i32
 store i32 %221, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %4)
 br label %222

222: ; preds = %214, %217
 %223 = icmp eq i32 %215, 0
 %224 = select i1 %223, i32 1, i32 65535
 %225 = load i32, ptr @nv_ismac, align 4
 %226 = icmp eq i32 %225, 0
 %227 = select i1 %226, i32 20, i32 4102
 %228 = call i32 @setsockopt(i32 %147, i32 %224, i32 %227, ptr %6, i32 16)
 call void @llvm.lifetime.end.p0(i64 16, ptr %6)
 %229 = zext nneg i32 %147 to i64
 br label %230

230: ; preds = %145, %203, %199, %153, %149, %222
 %231 = phi i64 [ -1, %145 ], [ %229, %222 ], [ -1, %149 ], [ -1, %153 ], [ -1, %199 ], [ -1, %203 ]
 call void @llvm.lifetime.end.p0(i64 16, ptr %13)
 ret i64 %231
}

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: memory(argmem: read)

declare i32 @socket(i32 , i32 , i32 ) 

declare i32 @connect(i32 , ptr , i32 ) 

declare i32 @close(i32 ) 

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: 
define i64 @nv_net_connect(ptr %0) {
 store i8 0, ptr @nv_nerr, align 16
 %2 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %3 = add i64 %2, -582
 %4 = icmp ult i64 %3, -600
 br i1 %4, label %7, label %5

5: ; preds = %1
 %6 = getelementptr inbounds i8, ptr @nv_nerr, i64 %2
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(19) %6, ptr align 1 dereferenceable(19) @.nvnet.str, i64 19, i1 false)
 br label %7

7: ; preds = %1, %5
 %8 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %9 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %10 = add i64 %9, %8
 %11 = icmp ugt i64 %10, 599
 br i1 %11, label %15, label %12

12: ; preds = %7
 %13 = getelementptr inbounds i8, ptr @nv_nerr, i64 %8
 %14 = add i64 %9, 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %13, ptr align 1 %0, i64 %14, i1 false)
 br label %15

15: ; preds = %7, %12
 %16 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %17 = add i64 %16, -598
 %18 = icmp ult i64 %17, -600
 br i1 %18, label %21, label %19

19: ; preds = %15
 %20 = getelementptr inbounds i8, ptr @nv_nerr, i64 %16
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(3) %20, ptr align 1 dereferenceable(3) @.nvnet.str.1, i64 3, i1 false)
 br label %21

21: ; preds = %15, %19
 %22 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %23 = icmp eq i64 %22, 0
 br i1 %23, label %24, label %30

24: ; preds = %30, %21
 %25 = phi i64 [ -1, %21 ], [ %36, %30 ]
 %26 = icmp slt i64 %25, 0
 br i1 %26, label %39, label %27

27: ; preds = %24
 %28 = add i64 %25, 1
 %29 = icmp ult i64 %28, %22
 br i1 %29, label %45, label %78

30: ; preds = %21, %30
 %31 = phi i64 [ %37, %30 ], [ 0, %21 ]
 %32 = phi i64 [ %36, %30 ], [ -1, %21 ]
 %33 = getelementptr inbounds i8, ptr %0, i64 %31
 %34 = load i8, ptr %33, align 1
 %35 = icmp eq i8 %34, 58
 %36 = select i1 %35, i64 %31, i64 %32
 %37 = add i64 %31, 1
 %38 = icmp eq i64 %37, %22
 br i1 %38, label %24, label %30

39: ; preds = %24
 %40 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %41 = add i64 %40, -578
 %42 = icmp ult i64 %41, -600
 br i1 %42, label %90, label %43

43: ; preds = %39
 %44 = getelementptr inbounds i8, ptr @nv_nerr, i64 %40
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(23) %44, ptr align 1 dereferenceable(23) @.nvnet.str.33, i64 23, i1 false)
 br label %90

45: ; preds = %27, %68
 %46 = phi i1 [ %71, %68 ], [ %29, %27 ]
 %47 = phi i64 [ %70, %68 ], [ %28, %27 ]
 %48 = phi i32 [ %69, %68 ], [ 0, %27 ]
 %49 = phi i64 [ %62, %68 ], [ 0, %27 ]
 %50 = getelementptr inbounds i8, ptr %0, i64 %47
 %51 = load i8, ptr %50, align 1
 %52 = add i8 %51, -58
 %53 = icmp ult i8 %52, -10
 br i1 %53, label %54, label %58

54: ; preds = %45
 %55 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %56 = add i64 %55, -582
 %57 = icmp ult i64 %56, -600
 br i1 %57, label %78, label %73

58: ; preds = %45
 %59 = mul i64 %49, 10
 %60 = add i8 %51, -48
 %61 = zext nneg i8 %60 to i64
 %62 = add i64 %59, %61
 %63 = icmp sgt i64 %62, 65535
 br i1 %63, label %64, label %68

64: ; preds = %58
 %65 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %66 = add i64 %65, -582
 %67 = icmp ult i64 %66, -600
 br i1 %67, label %78, label %73

68: ; preds = %58
 %69 = add i32 %48, 1
 %70 = add i64 %47, 1
 %71 = icmp ult i64 %70, %22
 %72 = icmp eq i64 %70, %22
 br i1 %72, label %78, label %45

73: ; preds = %64, %54
 %74 = phi i64 [ %55, %54 ], [ %65, %64 ]
 %75 = phi i64 [ %49, %54 ], [ %62, %64 ]
 %76 = phi i32 [ %48, %54 ], [ 1, %64 ]
 %77 = getelementptr inbounds i8, ptr @nv_nerr, i64 %74
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(19) %77, ptr align 1 dereferenceable(19) @.nvnet.str.34, i64 19, i1 false)
 br label %78

78: ; preds = %68, %73, %64, %54, %27
 %79 = phi i1 [ %46, %54 ], [ %46, %64 ], [ %29, %27 ], [ %46, %73 ], [ %71, %68 ]
 %80 = phi i64 [ %49, %54 ], [ %62, %64 ], [ 0, %27 ], [ %75, %73 ], [ %62, %68 ]
 %81 = phi i32 [ %48, %54 ], [ 1, %64 ], [ 0, %27 ], [ %76, %73 ], [ 1, %68 ]
 br i1 %79, label %90, label %82

82: ; preds = %78
 %83 = icmp eq i32 %81, 0
 br i1 %83, label %84, label %90

84: ; preds = %82
 %85 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %86 = add i64 %85, -582
 %87 = icmp ult i64 %86, -600
 br i1 %87, label %90, label %88

88: ; preds = %84
 %89 = getelementptr inbounds i8, ptr @nv_nerr, i64 %85
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(19) %89, ptr align 1 dereferenceable(19) @.nvnet.str.34, i64 19, i1 false)
 br label %90

90: ; preds = %82, %39, %43, %78, %84, %88
 %91 = phi i64 [ undef, %39 ], [ undef, %43 ], [ undef, %78 ], [ undef, %84 ], [ undef, %88 ], [ %80, %82 ]
 %92 = phi i1 [ true, %39 ], [ true, %43 ], [ true, %78 ], [ true, %84 ], [ true, %88 ], [ false, %82 ]
 br i1 %92, label %98, label %93

93: ; preds = %90
 %94 = add i64 %25, 1
 %95 = tail call ptr @malloc(i64 %94)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %95, ptr align 1 %0, i64 %25, i1 false)
 %96 = getelementptr inbounds i8, ptr %95, i64 %25
 store i8 0, ptr %96, align 1
 %97 = tail call i64 @nv_net_connect_hp(ptr %95, i64 %91, ptr %0)
 tail call void @free(ptr %95)
 br label %98

98: ; preds = %90, %93
 %99 = phi i64 [ %97, %93 ], [ -1, %90 ]
 ret i64 %99
}

; Function Attrs: allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr ) 

; Function Attrs: 
define i64 @nv_net_send_all(i64 %0, ptr %1, ptr %2) {
 %4 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %5 = trunc i64 %0 to i32
 br label %6

6: ; preds = %36, %3
 %7 = phi i64 [ 0, %3 ], [ %37, %36 ]
 %8 = icmp ult i64 %7, %4
 br i1 %8, label %9, label %38

9: ; preds = %6
 %10 = getelementptr inbounds i8, ptr %1, i64 %7
 %11 = sub i64 %4, %7
 %12 = tail call i64 @write(i32 %5, ptr %10, i64 %11)
 %13 = icmp sgt i64 %12, 0
 br i1 %13, label %34, label %14

14: ; preds = %9
 store i8 0, ptr @nv_nerr, align 16
 %15 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %16 = add i64 %15, -585
 %17 = icmp ult i64 %16, -600
 br i1 %17, label %20, label %18

18: ; preds = %14
 %19 = getelementptr inbounds i8, ptr @nv_nerr, i64 %15
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(16) %19, ptr align 1 dereferenceable(16) @.nvnet.str.3, i64 16, i1 false)
 br label %20

20: ; preds = %14, %18
 %21 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %22 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %23 = add i64 %22, %21
 %24 = icmp ugt i64 %23, 599
 br i1 %24, label %28, label %25

25: ; preds = %20
 %26 = getelementptr inbounds i8, ptr @nv_nerr, i64 %21
 %27 = add i64 %22, 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %26, ptr align 1 %2, i64 %27, i1 false)
 br label %28

28: ; preds = %20, %25
 %29 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %30 = add i64 %29, -573
 %31 = icmp ult i64 %30, -600
 br i1 %31, label %36, label %32

32: ; preds = %28
 %33 = getelementptr inbounds i8, ptr @nv_nerr, i64 %29
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(28) %33, ptr align 1 dereferenceable(28) @.nvnet.str.4, i64 28, i1 false)
 br label %36

34: ; preds = %9
 %35 = add i64 %12, %7
 br label %36

36: ; preds = %32, %28, %34
 %37 = phi i64 [ %35, %34 ], [ %7, %28 ], [ %7, %32 ]
 br i1 %13, label %6, label %38

38: ; preds = %6, %36
 %39 = phi i64 [ -1, %36 ], [ 0, %6 ]
 ret i64 %39
}

; Function Attrs: 

; Function Attrs: 
define ptr @nv_net_read_all(i64 %0, ptr %1) {
 %3 = tail call dereferenceable_or_null(4097) ptr @malloc(i64 4097)
 %4 = trunc i64 %0 to i32
 br label %5

5: ; preds = %14, %2
 %6 = phi i64 [ 0, %2 ], [ %22, %14 ]
 %7 = phi ptr [ %3, %2 ], [ %15, %14 ]
 %8 = phi i64 [ 4096, %2 ], [ %16, %14 ]
 %9 = icmp eq i64 %6, %8
 br i1 %9, label %10, label %14

10: ; preds = %5
 %11 = shl i64 %8, 1
 %12 = or disjoint i64 %11, 1
 %13 = tail call ptr @realloc(ptr %7, i64 %12)
 br label %14

14: ; preds = %10, %5
 %15 = phi ptr [ %13, %10 ], [ %7, %5 ]
 %16 = phi i64 [ %11, %10 ], [ %8, %5 ]
 %17 = getelementptr inbounds i8, ptr %15, i64 %6
 %18 = sub i64 %16, %6
 %19 = tail call i64 @read(i32 %4, ptr %17, i64 %18)
 %20 = icmp slt i64 %19, 1
 %21 = select i1 %20, i64 0, i64 %19
 %22 = add i64 %21, %6
 br i1 %20, label %23, label %5

23: ; preds = %14
 %24 = getelementptr inbounds i8, ptr %15, i64 %22
 store i8 0, ptr %24, align 1
 %25 = icmp eq ptr %1, null
 br i1 %25, label %27, label %26

26: ; preds = %23
 store i64 %22, ptr %1, align 8
 br label %27

27: ; preds = %26, %23
 ret ptr %15
}

; Function Attrs: allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: 
declare i64 @read(i32 , ptr , i64 ) 

; Function Attrs: 
define void @nv_net_shutdown_write(i64 %0) {
 %2 = trunc i64 %0 to i32
 %3 = tail call i32 @shutdown(i32 %2, i32 1)
 ret void
}

declare i32 @shutdown(i32 , i32 ) 

; Function Attrs: 
define void @nv_net_close(i64 %0) {
 %2 = trunc i64 %0 to i32
 %3 = tail call i32 @close(i32 %2)
 ret void
}

; Function Attrs: 
define ptr @nv_net_read_text(i64 %0) {
 %2 = tail call dereferenceable_or_null(4097) ptr @malloc(i64 4097)
 %3 = trunc i64 %0 to i32
 br label %4

4: ; preds = %13, %1
 %5 = phi i64 [ 0, %1 ], [ %21, %13 ]
 %6 = phi ptr [ %2, %1 ], [ %14, %13 ]
 %7 = phi i64 [ 4096, %1 ], [ %15, %13 ]
 %8 = icmp eq i64 %5, %7
 br i1 %8, label %9, label %13

9: ; preds = %4
 %10 = shl i64 %7, 1
 %11 = or disjoint i64 %10, 1
 %12 = tail call ptr @realloc(ptr %6, i64 %11)
 br label %13

13: ; preds = %9, %4
 %14 = phi ptr [ %12, %9 ], [ %6, %4 ]
 %15 = phi i64 [ %10, %9 ], [ %7, %4 ]
 %16 = getelementptr inbounds i8, ptr %14, i64 %5
 %17 = sub i64 %15, %5
 %18 = tail call i64 @read(i32 %3, ptr %16, i64 %17)
 %19 = icmp slt i64 %18, 1
 %20 = select i1 %19, i64 0, i64 %18
 %21 = add i64 %20, %5
 br i1 %19, label %22, label %4

22: ; preds = %13
 %23 = getelementptr inbounds i8, ptr %14, i64 %21
 store i8 0, ptr %23, align 1
 ret ptr %14
}

; Function Attrs: 
define i64 @nv_net_listen(i64 %0) {
 %2 = alloca [24 x i8], align 16
 %3 = alloca [2048 x i8], align 16
 %4 = alloca [2048 x i8], align 16
 %5 = alloca [2048 x i8], align 16
 %6 = alloca [2048 x i8], align 16
 %7 = alloca [24 x i8], align 16
 %8 = alloca [16 x i8], align 16
 %9 = alloca i32, align 4
 store i8 0, ptr @nv_nerr, align 16
 %10 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %11 = add i64 %10, -578
 %12 = icmp ult i64 %11, -600
 br i1 %12, label %15, label %13

13: ; preds = %1
 %14 = getelementptr inbounds i8, ptr @nv_nerr, i64 %10
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(23) %14, ptr align 1 dereferenceable(23) @.nvnet.str.5, i64 23, i1 false)
 br label %15

15: ; preds = %1, %13
 call void @llvm.lifetime.start.p0(i64 24, ptr %7)
 %16 = getelementptr inbounds [24 x i8], ptr %7, i64 0, i64 23
 store i8 0, ptr %16, align 1
 %17 = icmp eq i64 %0, 0
 br i1 %17, label %18, label %20

18: ; preds = %15
 %19 = getelementptr inbounds [24 x i8], ptr %7, i64 0, i64 22
 store i8 48, ptr %19, align 2
 br label %20

20: ; preds = %18, %15
 %21 = phi i32 [ 22, %18 ], [ 23, %15 ]
 %22 = icmp sgt i64 %0, 0
 br i1 %22, label %23, label %37

23: ; preds = %20
 %24 = zext nneg i32 %21 to i64
 br label %25

25: ; preds = %25, %23
 %26 = phi i64 [ %24, %23 ], [ %31, %25 ]
 %27 = phi i64 [ %0, %23 ], [ %33, %25 ]
 %28 = urem i64 %27, 10
 %29 = trunc i64 %28 to i8
 %30 = or disjoint i8 %29, 48
 %31 = add i64 %26, -1
 %32 = getelementptr inbounds [24 x i8], ptr %7, i64 0, i64 %31
 store i8 %30, ptr %32, align 1
 %33 = udiv i64 %27, 10
 %34 = icmp ult i64 %27, 10
 br i1 %34, label %35, label %25

35: ; preds = %25
 %36 = trunc i64 %31 to i32
 br label %37

37: ; preds = %35, %20
 %38 = phi i32 [ %21, %20 ], [ %36, %35 ]
 %39 = sext i32 %38 to i64
 %40 = getelementptr inbounds i8, ptr %7, i64 %39
 %41 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %42 = call i64 @strlen(ptr dereferenceable(1) %40)
 %43 = add i64 %42, %41
 %44 = icmp ugt i64 %43, 599
 br i1 %44, label %48, label %45

45: ; preds = %37
 %46 = getelementptr inbounds i8, ptr @nv_nerr, i64 %41
 %47 = add i64 %42, 1
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %46, ptr align 1 %40, i64 %47, i1 false)
 br label %48

48: ; preds = %37, %45
 call void @llvm.lifetime.end.p0(i64 24, ptr %7)
 %49 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %50 = add i64 %49, -598
 %51 = icmp ult i64 %50, -600
 br i1 %51, label %54, label %52

52: ; preds = %48
 %53 = getelementptr inbounds i8, ptr @nv_nerr, i64 %49
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(3) %53, ptr align 1 dereferenceable(3) @.nvnet.str.1, i64 3, i1 false)
 br label %54

54: ; preds = %48, %52
 call void @llvm.lifetime.start.p0(i64 16, ptr %8)
 call void @llvm.memset.p0.i64(ptr align 16 dereferenceable(16) %8, i8 0, i64 16, i1 false)
 %55 = load i32, ptr @nv_ismac, align 4
 %56 = icmp slt i32 %55, 0
 br i1 %56, label %57, label %62

57: ; preds = %54
 call void @llvm.lifetime.start.p0(i64 2048, ptr %6)
 %58 = call i32 @uname(ptr %6)
 %59 = load i8, ptr %6, align 16
 %60 = icmp eq i8 %59, 68
 %61 = zext i1 %60 to i32
 store i32 %61, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %6)
 br label %62

62: ; preds = %54, %57
 %63 = load i32, ptr @nv_ismac, align 4
 %64 = icmp eq i32 %63, 0
 br i1 %64, label %67, label %65

65: ; preds = %62
 store i8 16, ptr %8, align 16
 %66 = getelementptr inbounds [16 x i8], ptr %8, i64 0, i64 1
 store i8 2, ptr %66, align 1
 br label %68

67: ; preds = %62
 store i8 2, ptr %8, align 16
 br label %68

68: ; preds = %67, %65
 %69 = lshr i64 %0, 8
 %70 = trunc i64 %69 to i8
 %71 = getelementptr inbounds [16 x i8], ptr %8, i64 0, i64 2
 store i8 %70, ptr %71, align 2
 %72 = trunc i64 %0 to i8
 %73 = getelementptr inbounds [16 x i8], ptr %8, i64 0, i64 3
 store i8 %72, ptr %73, align 1
 %74 = tail call i32 @socket(i32 2, i32 1, i32 0)
 %75 = icmp slt i32 %74, 0
 br i1 %75, label %76, label %82

76: ; preds = %68
 %77 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %78 = add i64 %77, -580
 %79 = icmp ult i64 %78, -600
 br i1 %79, label %172, label %80

80: ; preds = %76
 %81 = getelementptr inbounds i8, ptr @nv_nerr, i64 %77
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(21) %81, ptr align 1 dereferenceable(21) @.nvnet.str.2, i64 21, i1 false)
 br label %172

82: ; preds = %68
 call void @llvm.lifetime.start.p0(i64 4, ptr %9)
 store i32 1, ptr %9, align 4
 %83 = load i32, ptr @nv_ismac, align 4
 %84 = icmp slt i32 %83, 0
 br i1 %84, label %85, label %90

85: ; preds = %82
 call void @llvm.lifetime.start.p0(i64 2048, ptr %5)
 %86 = call i32 @uname(ptr %5)
 %87 = load i8, ptr %5, align 16
 %88 = icmp eq i8 %87, 68
 %89 = zext i1 %88 to i32
 store i32 %89, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %5)
 br label %90

90: ; preds = %82, %85
 %91 = load i32, ptr @nv_ismac, align 4
 %92 = icmp eq i32 %91, 0
 %93 = select i1 %92, i32 1, i32 65535
 %94 = icmp slt i32 %91, 0
 br i1 %94, label %95, label %100

95: ; preds = %90
 call void @llvm.lifetime.start.p0(i64 2048, ptr %4)
 %96 = call i32 @uname(ptr %4)
 %97 = load i8, ptr %4, align 16
 %98 = icmp eq i8 %97, 68
 %99 = zext i1 %98 to i32
 store i32 %99, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %4)
 br label %100

100: ; preds = %90, %95
 %101 = load i32, ptr @nv_ismac, align 4
 %102 = icmp eq i32 %101, 0
 %103 = select i1 %102, i32 2, i32 4
 %104 = call i32 @setsockopt(i32 %74, i32 %93, i32 %103, ptr %9, i32 4)
 %105 = icmp ugt i64 %0, 65535
 br i1 %105, label %109, label %106

106: ; preds = %100
 %107 = call i32 @bind(i32 %74, ptr %8, i32 16)
 %108 = icmp slt i32 %107, 0
 br i1 %108, label %109, label %167

109: ; preds = %106, %100
 %110 = call i32 @close(i32 %74)
 %111 = icmp slt i64 %0, 1024
 br i1 %111, label %112, label %121

112: ; preds = %109
 %113 = call i32 @geteuid()
 %114 = icmp eq i32 %113, 0
 br i1 %114, label %121, label %115

115: ; preds = %112
 %116 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %117 = add i64 %116, -569
 %118 = icmp ult i64 %117, -600
 br i1 %118, label %170, label %119

119: ; preds = %115
 %120 = getelementptr inbounds i8, ptr @nv_nerr, i64 %116
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(32) %120, ptr align 1 dereferenceable(32) @.nvnet.str.6, i64 32, i1 false)
 br label %170

121: ; preds = %112, %109
 %122 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %123 = add i64 %122, -567
 %124 = icmp ult i64 %123, -600
 br i1 %124, label %127, label %125

125: ; preds = %121
 %126 = getelementptr inbounds i8, ptr @nv_nerr, i64 %122
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(34) %126, ptr align 1 dereferenceable(34) @.nvnet.str.7, i64 34, i1 false)
 br label %127

127: ; preds = %121, %125
 %128 = load i32, ptr @nv_ismac, align 4
 %129 = icmp slt i32 %128, 0
 br i1 %129, label %130, label %135

130: ; preds = %127
 call void @llvm.lifetime.start.p0(i64 2048, ptr %3)
 %131 = call i32 @uname(ptr %3)
 %132 = load i8, ptr %3, align 16
 %133 = icmp eq i8 %132, 68
 %134 = zext i1 %133 to i32
 store i32 %134, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %3)
 br label %135

135: ; preds = %127, %130
 %136 = load i32, ptr @nv_ismac, align 4
 %137 = icmp eq i32 %136, 0
 %138 = select i1 %137, i64 98, i64 48
 call void @llvm.lifetime.start.p0(i64 24, ptr %2)
 %139 = getelementptr inbounds [24 x i8], ptr %2, i64 0, i64 23
 store i8 0, ptr %139, align 1
 br label %140

140: ; preds = %140, %135
 %141 = phi i64 [ 23, %135 ], [ %146, %140 ]
 %142 = phi i64 [ %138, %135 ], [ %148, %140 ]
 %143 = urem i64 %142, 10
 %144 = trunc i64 %143 to i8
 %145 = or disjoint i8 %144, 48
 %146 = add i64 %141, -1
 %147 = getelementptr inbounds [24 x i8], ptr %2, i64 0, i64 %146
 store i8 %145, ptr %147, align 1
 %148 = udiv i64 %142, 10
 %149 = icmp ult i64 %142, 10
 br i1 %149, label %150, label %140

150: ; preds = %140
 %151 = shl i64 %146, 32
 %152 = ashr exact i64 %151, 32
 %153 = getelementptr inbounds i8, ptr %2, i64 %152
 %154 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %155 = call i64 @strlen(ptr dereferenceable(1) %153)
 %156 = add i64 %155, %154
 %157 = icmp ugt i64 %156, 599
 br i1 %157, label %161, label %158

158: ; preds = %150
 %159 = getelementptr inbounds i8, ptr @nv_nerr, i64 %154
 %160 = add i64 %155, 1
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %159, ptr align 1 %153, i64 %160, i1 false)
 br label %161

161: ; preds = %150, %158
 call void @llvm.lifetime.end.p0(i64 24, ptr %2)
 %162 = call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %163 = add i64 %162, -599
 %164 = icmp ult i64 %163, -600
 br i1 %164, label %170, label %165

165: ; preds = %161
 %166 = getelementptr inbounds i8, ptr @nv_nerr, i64 %162
 store i16 41, ptr %166, align 1
 br label %170

167: ; preds = %106
 %168 = call i32 @listen(i32 %74, i32 128)
 %169 = zext nneg i32 %74 to i64
 br label %170

170: ; preds = %165, %161, %119, %115, %167
 %171 = phi i64 [ %169, %167 ], [ -1, %115 ], [ -1, %119 ], [ -1, %161 ], [ -1, %165 ]
 call void @llvm.lifetime.end.p0(i64 4, ptr %9)
 br label %172

172: ; preds = %80, %76, %170
 %173 = phi i64 [ %171, %170 ], [ -1, %76 ], [ -1, %80 ]
 call void @llvm.lifetime.end.p0(i64 16, ptr %8)
 ret i64 %173
}

; Function Attrs: nocallback memory(argmem: write)

declare i32 @setsockopt(i32 , i32 , i32 , ptr , i32 ) 

declare i32 @bind(i32 , ptr , i32 ) 

declare i32 @geteuid() 

declare i32 @listen(i32 , i32 ) 

; Function Attrs: 
define i64 @nv_net_accept(i64 %0) {
 %2 = alloca [2048 x i8], align 16
 %3 = alloca [2048 x i8], align 16
 %4 = alloca [2 x i64], align 16
 store i8 0, ptr @nv_nerr, align 16
 %5 = trunc i64 %0 to i32
 %6 = tail call i32 @accept(i32 %5, ptr null, ptr null)
 %7 = icmp slt i32 %6, 0
 br i1 %7, label %8, label %14

8: ; preds = %1
 %9 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %10 = add i64 %9, -578
 %11 = icmp ult i64 %10, -600
 br i1 %11, label %39, label %12

12: ; preds = %8
 %13 = getelementptr inbounds i8, ptr @nv_nerr, i64 %9
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(23) %13, ptr align 1 dereferenceable(23) @.nvnet.str.9, i64 23, i1 false)
 br label %39

14: ; preds = %1
 call void @llvm.lifetime.start.p0(i64 16, ptr %4)
 store i64 10, ptr %4, align 16
 %15 = getelementptr inbounds [2 x i64], ptr %4, i64 0, i64 1
 store i64 0, ptr %15, align 8
 %16 = load i32, ptr @nv_ismac, align 4
 %17 = icmp slt i32 %16, 0
 br i1 %17, label %18, label %23

18: ; preds = %14
 call void @llvm.lifetime.start.p0(i64 2048, ptr %3)
 %19 = call i32 @uname(ptr %3)
 %20 = load i8, ptr %3, align 16
 %21 = icmp eq i8 %20, 68
 %22 = zext i1 %21 to i32
 store i32 %22, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %3)
 br label %23

23: ; preds = %18, %14
 %24 = load i32, ptr @nv_ismac, align 4
 %25 = icmp slt i32 %24, 0
 br i1 %25, label %26, label %31

26: ; preds = %23
 call void @llvm.lifetime.start.p0(i64 2048, ptr %2)
 %27 = call i32 @uname(ptr %2)
 %28 = load i8, ptr %2, align 16
 %29 = icmp eq i8 %28, 68
 %30 = zext i1 %29 to i32
 store i32 %30, ptr @nv_ismac, align 4
 call void @llvm.lifetime.end.p0(i64 2048, ptr %2)
 br label %31

31: ; preds = %23, %26
 %32 = icmp eq i32 %24, 0
 %33 = select i1 %32, i32 1, i32 65535
 %34 = load i32, ptr @nv_ismac, align 4
 %35 = icmp eq i32 %34, 0
 %36 = select i1 %35, i32 20, i32 4102
 %37 = call i32 @setsockopt(i32 %6, i32 %33, i32 %36, ptr %4, i32 16)
 call void @llvm.lifetime.end.p0(i64 16, ptr %4)
 %38 = zext nneg i32 %6 to i64
 br label %39

39: ; preds = %12, %8, %31
 %40 = phi i64 [ %38, %31 ], [ -1, %8 ], [ -1, %12 ]
 ret i64 %40
}

declare i32 @accept(i32 , ptr , ptr ) 

; Function Attrs: 
define ptr @nv_net_read_some(i64 %0) {
 %2 = tail call dereferenceable_or_null(65537) ptr @malloc(i64 65537)
 %3 = trunc i64 %0 to i32
 %4 = tail call i64 @read(i32 %3, ptr %2, i64 65536)
 %5 = tail call i64 @llvm.smax.i64(i64 %4, i64 0)
 %6 = getelementptr inbounds i8, ptr %2, i64 %5
 store i8 0, ptr %6, align 1
 ret ptr %2
}

; Function Attrs: 
define void @nv_net_reply(i64 %0, ptr %1) {
 %3 = tail call i64 @nv_net_send_all(i64 %0, ptr %1, ptr @.nvnet.str.10)
 %4 = trunc i64 %0 to i32
 %5 = tail call i32 @close(i32 %4)
 ret void
}

; Function Attrs: 
define i64 @nv_http_do(ptr %0, ptr %1, ptr %2, ptr %3, ptr %4) {
 %6 = alloca [24 x i8], align 16
 %7 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %8 = tail call i64 @strlen(ptr dereferenceable(1) %2)
 %9 = tail call i64 @strlen(ptr dereferenceable(1) %3)
 %10 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %11 = icmp eq ptr %4, null
 br i1 %11, label %14, label %12

12: ; preds = %5
 %13 = tail call i64 @strlen(ptr dereferenceable(1) %4)
 br label %14

14: ; preds = %5, %12
 %15 = phi i64 [ %13, %12 ], [ 0, %5 ]
 %16 = icmp eq i64 %8, 0
 br i1 %16, label %17, label %27

17: ; preds = %27, %14
 %18 = phi i64 [ 0, %14 ], [ %35, %27 ]
 %19 = add i64 %7, 2
 %20 = add i64 %19, %8
 %21 = tail call ptr @malloc(i64 %20)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %21, ptr align 1 %1, i64 %7, i1 false)
 %22 = getelementptr inbounds i8, ptr %21, i64 %7
 store i8 58, ptr %22, align 1
 %23 = getelementptr inbounds i8, ptr %22, i64 1
 %24 = add i64 %8, 1
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %23, ptr align 1 %2, i64 %24, i1 false)
 %25 = tail call i64 @nv_net_connect_hp(ptr %1, i64 %18, ptr %21)
 %26 = icmp slt i64 %25, 0
 br i1 %26, label %496, label %38

27: ; preds = %14, %27
 %28 = phi i64 [ %35, %27 ], [ 0, %14 ]
 %29 = phi i64 [ %36, %27 ], [ 0, %14 ]
 %30 = mul i64 %28, 10
 %31 = getelementptr inbounds i8, ptr %2, i64 %29
 %32 = load i8, ptr %31, align 1
 %33 = sext i8 %32 to i64
 %34 = add i64 %30, -48
 %35 = add i64 %34, %33
 %36 = add i64 %29, 1
 %37 = icmp eq i64 %36, %8
 br i1 %37, label %17, label %27

38: ; preds = %17
 %39 = add i64 %7, 300
 %40 = add i64 %39, %9
 %41 = add i64 %40, %10
 %42 = add i64 %41, %15
 %43 = tail call ptr @malloc(i64 %42)
 %44 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %43, ptr align 1 %0, i64 %44, i1 false)
 %45 = getelementptr inbounds i8, ptr %43, i64 %44
 store i8 32, ptr %45, align 1
 %46 = add i64 %44, 1
 %47 = tail call i64 @strlen(ptr dereferenceable(1) %3)
 %48 = getelementptr inbounds i8, ptr %43, i64 %46
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %48, ptr align 1 %3, i64 %47, i1 false)
 %49 = add i64 %47, %46
 %50 = getelementptr inbounds i8, ptr %43, i64 %49
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(17) %50, ptr align 1 dereferenceable(17) @.nvnet.str.12, i64 17, i1 false)
 %51 = add i64 %49, 17
 %52 = tail call i64 @strlen(ptr dereferenceable(1) %1)
 %53 = getelementptr inbounds i8, ptr %43, i64 %51
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %53, ptr align 1 %1, i64 %52, i1 false)
 %54 = add i64 %52, %51
 %55 = getelementptr inbounds i8, ptr %43, i64 %54
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(51) %55, ptr align 1 dereferenceable(51) @.nvnet.str.13, i64 51, i1 false)
 %56 = add i64 %54, 51
 br i1 %11, label %90, label %57

57: ; preds = %38
 call void @llvm.lifetime.start.p0(i64 24, ptr %6)
 %58 = getelementptr inbounds [24 x i8], ptr %6, i64 0, i64 23
 store i8 0, ptr %58, align 1
 %59 = icmp eq i64 %15, 0
 br i1 %59, label %60, label %62

60: ; preds = %57
 %61 = getelementptr inbounds [24 x i8], ptr %6, i64 0, i64 22
 store i8 48, ptr %61, align 2
 br label %62

62: ; preds = %60, %57
 %63 = phi i32 [ 23, %57 ], [ 22, %60 ]
 %64 = icmp eq i64 %15, 0
 br i1 %64, label %79, label %65

65: ; preds = %62
 %66 = zext nneg i32 %63 to i64
 br label %67

67: ; preds = %65, %67
 %68 = phi i64 [ %66, %65 ], [ %73, %67 ]
 %69 = phi i64 [ %15, %65 ], [ %75, %67 ]
 %70 = urem i64 %69, 10
 %71 = trunc i64 %70 to i8
 %72 = or disjoint i8 %71, 48
 %73 = add i64 %68, -1
 %74 = getelementptr inbounds [24 x i8], ptr %6, i64 0, i64 %73
 store i8 %72, ptr %74, align 1
 %75 = udiv i64 %69, 10
 %76 = icmp ult i64 %69, 10
 br i1 %76, label %77, label %67

77: ; preds = %67
 %78 = trunc i64 %73 to i32
 br label %79

79: ; preds = %77, %62
 %80 = phi i32 [ %63, %62 ], [ %78, %77 ]
 %81 = getelementptr inbounds i8, ptr %43, i64 %56
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(57) %81, ptr align 1 dereferenceable(57) @.nvnet.str.14, i64 57, i1 false)
 %82 = add i64 %54, 108
 %83 = sext i32 %80 to i64
 %84 = getelementptr inbounds i8, ptr %6, i64 %83
 %85 = call i64 @strlen(ptr dereferenceable(1) %84)
 %86 = getelementptr inbounds i8, ptr %43, i64 %82
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %86, ptr align 1 %84, i64 %85, i1 false)
 %87 = add i64 %85, %82
 %88 = getelementptr inbounds i8, ptr %43, i64 %87
 store i16 2573, ptr %88, align 1
 %89 = add i64 %87, 2
 call void @llvm.lifetime.end.p0(i64 24, ptr %6)
 br label %90

90: ; preds = %38, %79
 %91 = phi i64 [ %89, %79 ], [ %56, %38 ]
 %92 = getelementptr inbounds i8, ptr %43, i64 %91
 store i16 2573, ptr %92, align 1
 %93 = add i64 %91, 2
 br i1 %11, label %98, label %94

94: ; preds = %90
 %95 = tail call i64 @strlen(ptr dereferenceable(1) %4)
 %96 = getelementptr inbounds i8, ptr %43, i64 %93
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %96, ptr align 1 %4, i64 %95, i1 false)
 %97 = add i64 %95, %93
 br label %98

98: ; preds = %94, %90
 %99 = phi i64 [ %97, %94 ], [ %93, %90 ]
 %100 = getelementptr inbounds i8, ptr %43, i64 %99
 store i8 0, ptr %100, align 1
 %101 = tail call i64 @nv_net_send_all(i64 %25, ptr %43, ptr %21)
 tail call void @free(ptr %43)
 %102 = icmp slt i64 %101, 0
 br i1 %102, label %103, label %106

103: ; preds = %98
 %104 = trunc i64 %25 to i32
 %105 = tail call i32 @close(i32 %104)
 br label %496

106: ; preds = %98
 %107 = tail call dereferenceable_or_null(4097) ptr @malloc(i64 4097)
 %108 = trunc i64 %25 to i32
 br label %109

109: ; preds = %118, %106
 %110 = phi i64 [ 0, %106 ], [ %126, %118 ]
 %111 = phi ptr [ %107, %106 ], [ %119, %118 ]
 %112 = phi i64 [ 4096, %106 ], [ %120, %118 ]
 %113 = icmp eq i64 %110, %112
 br i1 %113, label %114, label %118

114: ; preds = %109
 %115 = shl i64 %112, 1
 %116 = or disjoint i64 %115, 1
 %117 = tail call ptr @realloc(ptr %111, i64 %116)
 br label %118

118: ; preds = %114, %109
 %119 = phi ptr [ %117, %114 ], [ %111, %109 ]
 %120 = phi i64 [ %115, %114 ], [ %112, %109 ]
 %121 = getelementptr inbounds i8, ptr %119, i64 %110
 %122 = sub i64 %120, %110
 %123 = tail call i64 @read(i32 %108, ptr %121, i64 %122)
 %124 = icmp slt i64 %123, 1
 %125 = select i1 %124, i64 0, i64 %123
 %126 = add i64 %125, %110
 br i1 %124, label %127, label %109

127: ; preds = %118
 %128 = getelementptr inbounds i8, ptr %119, i64 %126
 store i8 0, ptr %128, align 1
 %129 = tail call i32 @close(i32 %108)
 tail call void @free(ptr %21)
 %130 = icmp sgt i64 %126, 3
 br i1 %130, label %131, label %156

131: ; preds = %127
 %132 = add i64 %125, -3
 %133 = add i64 %132, %110
 br label %134

134: ; preds = %131, %152
 %135 = phi i64 [ %154, %152 ], [ 3, %131 ]
 %136 = phi i64 [ %153, %152 ], [ 0, %131 ]
 %137 = getelementptr inbounds i8, ptr %119, i64 %136
 %138 = load i8, ptr %137, align 1
 %139 = icmp eq i8 %138, 13
 br i1 %139, label %140, label %152

140: ; preds = %134
 %141 = getelementptr i8, ptr %137, i64 1
 %142 = load i8, ptr %141, align 1
 %143 = icmp eq i8 %142, 10
 br i1 %143, label %144, label %152

144: ; preds = %140
 %145 = getelementptr i8, ptr %137, i64 2
 %146 = load i8, ptr %145, align 1
 %147 = icmp eq i8 %146, 13
 br i1 %147, label %148, label %152

148: ; preds = %144
 %149 = getelementptr inbounds i8, ptr %119, i64 %135
 %150 = load i8, ptr %149, align 1
 %151 = icmp eq i8 %150, 10
 br i1 %151, label %156, label %152

152: ; preds = %134, %140, %144, %148
 %153 = add i64 %136, 1
 %154 = add i64 %136, 4
 %155 = icmp eq i64 %153, %133
 br i1 %155, label %156, label %134

156: ; preds = %152, %148, %127
 %157 = phi ptr [ null, %127 ], [ null, %152 ], [ %137, %148 ]
 %158 = icmp eq ptr %157, null
 br i1 %158, label %159, label %165

159: ; preds = %156
 store i8 0, ptr @nv_nerr, align 16
 %160 = tail call i64 @strlen(ptr dereferenceable(1) @nv_nerr)
 %161 = add i64 %160, -548
 %162 = icmp ult i64 %161, -600
 br i1 %162, label %496, label %163

163: ; preds = %159
 %164 = getelementptr inbounds i8, ptr @nv_nerr, i64 %160
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(53) %164, ptr align 1 dereferenceable(53) @.nvnet.str.16, i64 53, i1 false)
 br label %496

165: ; preds = %156
 %166 = ptrtoint ptr %157 to i64
 %167 = ptrtoint ptr %119 to i64
 %168 = sub i64 %166, %167
 %169 = add i64 %168, 1
 %170 = tail call ptr @malloc(i64 %169)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %170, ptr align 1 %119, i64 %168, i1 false)
 %171 = getelementptr inbounds i8, ptr %170, i64 %168
 store i8 0, ptr %171, align 1
 %172 = getelementptr inbounds i8, ptr %157, i64 4
 %173 = ptrtoint ptr %128 to i64
 %174 = ptrtoint ptr %172 to i64
 %175 = sub i64 %173, %174
 %176 = icmp eq ptr %157, %119
 br i1 %176, label %186, label %177

177: ; preds = %165
 %178 = tail call i64 @llvm.umax.i64(i64 %168, i64 1)
 br label %179

179: ; preds = %177, %183
 %180 = phi i64 [ %184, %183 ], [ 0, %177 ]
 %181 = getelementptr inbounds i8, ptr %170, i64 %180
 %182 = load i8, ptr %181, align 1
 switch i8 %182, label %183 [
 i8 13, label %186
 i8 10, label %186
 ]

183: ; preds = %179
 %184 = add i64 %180, 1
 %185 = icmp eq i64 %184, %178
 br i1 %185, label %186, label %179

186: ; preds = %183, %179, %179, %165
 %187 = phi i64 [ 0, %165 ], [ %178, %183 ], [ %180, %179 ], [ %180, %179 ]
 %188 = icmp eq i64 %187, 0
 br i1 %188, label %197, label %189

189: ; preds = %186, %194
 %190 = phi i64 [ %195, %194 ], [ 0, %186 ]
 %191 = getelementptr inbounds i8, ptr %170, i64 %190
 %192 = load i8, ptr %191, align 1
 %193 = icmp eq i8 %192, 32
 br i1 %193, label %197, label %194

194: ; preds = %189
 %195 = add i64 %190, 1
 %196 = icmp eq i64 %195, %187
 br i1 %196, label %197, label %189

197: ; preds = %189, %194, %186
 %198 = phi i64 [ 0, %186 ], [ %190, %189 ], [ %187, %194 ]
 %199 = icmp ult i64 %198, %187
 br i1 %199, label %200, label %208

200: ; preds = %197, %205
 %201 = phi i64 [ %206, %205 ], [ %198, %197 ]
 %202 = getelementptr inbounds i8, ptr %170, i64 %201
 %203 = load i8, ptr %202, align 1
 %204 = icmp eq i8 %203, 32
 br i1 %204, label %205, label %208

205: ; preds = %200
 %206 = add i64 %201, 1
 %207 = icmp eq i64 %206, %187
 br i1 %207, label %208, label %200

208: ; preds = %200, %205, %197
 %209 = phi i64 [ %198, %197 ], [ %201, %200 ], [ %187, %205 ]
 store i64 0, ptr @nv_hcode, align 8
 %210 = icmp ult i64 %209, %187
 br i1 %210, label %211, label %225

211: ; preds = %208, %218
 %212 = phi i64 [ %223, %218 ], [ %209, %208 ]
 %213 = phi i64 [ %222, %218 ], [ 0, %208 ]
 %214 = getelementptr inbounds i8, ptr %170, i64 %212
 %215 = load i8, ptr %214, align 1
 %216 = add i8 %215, -48
 %217 = icmp ult i8 %216, 10
 br i1 %217, label %218, label %225

218: ; preds = %211
 %219 = mul i64 %213, 10
 %220 = add i8 %215, -48
 %221 = zext nneg i8 %220 to i64
 %222 = add i64 %219, %221
 store i64 %222, ptr @nv_hcode, align 8
 %223 = add i64 %212, 1
 %224 = icmp eq i64 %223, %187
 br i1 %224, label %225, label %211

225: ; preds = %218, %211, %208
 %226 = icmp ult i64 %209, %187
 br i1 %226, label %227, label %235

227: ; preds = %225, %232
 %228 = phi i64 [ %233, %232 ], [ %209, %225 ]
 %229 = getelementptr inbounds i8, ptr %170, i64 %228
 %230 = load i8, ptr %229, align 1
 %231 = icmp eq i8 %230, 32
 br i1 %231, label %235, label %232

232: ; preds = %227
 %233 = add i64 %228, 1
 %234 = icmp eq i64 %233, %187
 br i1 %234, label %235, label %227

235: ; preds = %227, %232, %225
 %236 = phi i64 [ %209, %225 ], [ %228, %227 ], [ %187, %232 ]
 %237 = icmp ult i64 %236, %187
 br i1 %237, label %238, label %246

238: ; preds = %235, %243
 %239 = phi i64 [ %244, %243 ], [ %236, %235 ]
 %240 = getelementptr inbounds i8, ptr %170, i64 %239
 %241 = load i8, ptr %240, align 1
 %242 = icmp eq i8 %241, 32
 br i1 %242, label %243, label %246

243: ; preds = %238
 %244 = add i64 %239, 1
 %245 = icmp eq i64 %244, %187
 br i1 %245, label %246, label %238

246: ; preds = %238, %243, %235
 %247 = phi i64 [ %236, %235 ], [ %239, %238 ], [ %187, %243 ]
 %248 = getelementptr inbounds i8, ptr %170, i64 %247
 %249 = sub i64 %187, %247
 %250 = add i64 %249, 1
 %251 = tail call ptr @malloc(i64 %250)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %251, ptr align 1 %248, i64 %249, i1 false)
 %252 = getelementptr inbounds i8, ptr %251, i64 %249
 store i8 0, ptr %252, align 1
 store ptr %251, ptr @nv_hstat, align 8
 %253 = icmp eq i64 %187, %247
 br i1 %253, label %254, label %257

254: ; preds = %246
 tail call void @free(ptr %251)
 %255 = tail call dereferenceable_or_null(14) ptr @malloc(i64 14)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 dereferenceable(13) %255, ptr align 1 dereferenceable(13) @.nvnet.str.17, i64 13, i1 false)
 %256 = getelementptr inbounds i8, ptr %255, i64 13
 store i8 0, ptr %256, align 1
 store ptr %255, ptr @nv_hstat, align 8
 br label %257

257: ; preds = %254, %246
 store ptr null, ptr @nv_hloc, align 8
 %258 = icmp ult i64 %187, %168
 br i1 %258, label %259, label %488

259: ; preds = %257
 %260 = load ptr, ptr @nv_hloc, align 8
 %261 = getelementptr i8, ptr %170, i64 -1
 br label %262

262: ; preds = %259, %378
 %263 = phi i64 [ %187, %259 ], [ %286, %378 ]
 %264 = phi i32 [ 0, %259 ], [ %380, %378 ]
 %265 = phi ptr [ %260, %259 ], [ %379, %378 ]
 %266 = add i64 %263, 1
 %267 = tail call i64 @llvm.umax.i64(i64 %168, i64 %266)
 br label %268

268: ; preds = %262, %272
 %269 = phi i64 [ %263, %262 ], [ %273, %272 ]
 %270 = getelementptr inbounds i8, ptr %170, i64 %269
 %271 = load i8, ptr %270, align 1
 switch i8 %271, label %275 [
 i8 13, label %272
 i8 10, label %272
 ]

272: ; preds = %268, %268
 %273 = add i64 %269, 1
 %274 = icmp ult i64 %273, %168
 br i1 %274, label %268, label %275

275: ; preds = %268, %272
 %276 = phi i64 [ %269, %268 ], [ %267, %272 ]
 %277 = icmp ult i64 %276, %168
 br i1 %277, label %278, label %285

278: ; preds = %275, %282
 %279 = phi i64 [ %283, %282 ], [ %276, %275 ]
 %280 = getelementptr inbounds i8, ptr %170, i64 %279
 %281 = load i8, ptr %280, align 1
 switch i8 %281, label %282 [
 i8 13, label %285
 i8 10, label %285
 ]

282: ; preds = %278
 %283 = add i64 %279, 1
 %284 = icmp ult i64 %283, %168
 br i1 %284, label %278, label %285

285: ; preds = %282, %278, %278, %275
 %286 = phi i64 [ %276, %275 ], [ %168, %282 ], [ %279, %278 ], [ %279, %278 ]
 %287 = icmp ult i64 %276, %286
 br i1 %287, label %288, label %378

288: ; preds = %285, %293
 %289 = phi i64 [ %294, %293 ], [ %276, %285 ]
 %290 = getelementptr inbounds i8, ptr %170, i64 %289
 %291 = load i8, ptr %290, align 1
 %292 = icmp eq i8 %291, 58
 br i1 %292, label %296, label %293

293: ; preds = %288
 %294 = add i64 %289, 1
 %295 = icmp eq i64 %294, %286
 br i1 %295, label %378, label %288

296: ; preds = %288
 %297 = getelementptr inbounds i8, ptr %170, i64 %276
 %298 = sub i64 %289, %276
 %299 = add i64 %298, 1
 %300 = tail call ptr @malloc(i64 %299)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %300, ptr align 1 %297, i64 %298, i1 false)
 %301 = getelementptr inbounds i8, ptr %300, i64 %298
 store i8 0, ptr %301, align 1
 %302 = icmp eq i64 %289, %276
 br i1 %302, label %314, label %303

303: ; preds = %296, %311
 %304 = phi i64 [ %312, %311 ], [ 0, %296 ]
 %305 = getelementptr inbounds i8, ptr %300, i64 %304
 %306 = load i8, ptr %305, align 1
 %307 = add i8 %306, -65
 %308 = icmp ult i8 %307, 26
 br i1 %308, label %309, label %311

309: ; preds = %303
 %310 = or disjoint i8 %306, 32
 store i8 %310, ptr %305, align 1
 br label %311

311: ; preds = %309, %303
 %312 = add i64 %304, 1
 %313 = icmp eq i64 %312, %298
 br i1 %313, label %314, label %303

314: ; preds = %311, %296
 %315 = add i64 %289, 1
 %316 = icmp ult i64 %315, %286
 br i1 %316, label %317, label %324

317: ; preds = %314, %321
 %318 = phi i64 [ %322, %321 ], [ %315, %314 ]
 %319 = getelementptr inbounds i8, ptr %170, i64 %318
 %320 = load i8, ptr %319, align 1
 switch i8 %320, label %324 [
 i8 32, label %321
 i8 9, label %321
 ]

321: ; preds = %317, %317
 %322 = add i64 %318, 1
 %323 = icmp ult i64 %322, %286
 br i1 %323, label %317, label %324

324: ; preds = %321, %317, %314
 %325 = phi i64 [ %315, %314 ], [ %286, %321 ], [ %318, %317 ]
 %326 = icmp ugt i64 %286, %325
 br i1 %326, label %327, label %334

327: ; preds = %324, %331
 %328 = phi i64 [ %332, %331 ], [ %286, %324 ]
 %329 = getelementptr i8, ptr %261, i64 %328
 %330 = load i8, ptr %329, align 1
 switch i8 %330, label %334 [
 i8 32, label %331
 i8 9, label %331
 ]

331: ; preds = %327, %327
 %332 = add i64 %328, -1
 %333 = icmp ugt i64 %332, %325
 br i1 %333, label %327, label %334

334: ; preds = %331, %327, %324
 %335 = phi i64 [ %286, %324 ], [ %325, %331 ], [ %328, %327 ]
 %336 = icmp eq ptr %265, null
 %337 = icmp eq i64 %298, 8
 %338 = and i1 %337, %336
 br i1 %338, label %339, label %348

339: ; preds = %334
 %340 = tail call i32 @bcmp(ptr dereferenceable(8) %300, ptr dereferenceable(8) @.nvnet.str.18, i64 8)
 %341 = icmp eq i32 %340, 0
 br i1 %341, label %342, label %348

342: ; preds = %339
 %343 = getelementptr inbounds i8, ptr %170, i64 %325
 %344 = sub i64 %335, %325
 %345 = add i64 %344, 1
 %346 = tail call ptr @malloc(i64 %345)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %346, ptr align 1 %343, i64 %344, i1 false)
 %347 = getelementptr inbounds i8, ptr %346, i64 %344
 store i8 0, ptr %347, align 1
 store ptr %346, ptr @nv_hloc, align 8
 br label %348

348: ; preds = %342, %339, %334
 %349 = phi ptr [ %346, %342 ], [ %265, %339 ], [ %265, %334 ]
 %350 = icmp eq i64 %298, 17
 br i1 %350, label %351, label %376

351: ; preds = %348
 %352 = tail call i32 @bcmp(ptr dereferenceable(17) %300, ptr dereferenceable(17) @.nvnet.str.19, i64 17)
 %353 = icmp eq i32 %352, 0
 br i1 %353, label %354, label %376

354: ; preds = %351
 %355 = getelementptr inbounds i8, ptr %170, i64 %325
 %356 = sub i64 %335, %325
 %357 = add i64 %356, 1
 %358 = tail call ptr @malloc(i64 %357)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %358, ptr align 1 %355, i64 %356, i1 false)
 %359 = getelementptr inbounds i8, ptr %358, i64 %356
 store i8 0, ptr %359, align 1
 %360 = icmp eq i64 %335, %325
 br i1 %360, label %372, label %361

361: ; preds = %354, %369
 %362 = phi i64 [ %370, %369 ], [ 0, %354 ]
 %363 = getelementptr inbounds i8, ptr %358, i64 %362
 %364 = load i8, ptr %363, align 1
 %365 = add i8 %364, -65
 %366 = icmp ult i8 %365, 26
 br i1 %366, label %367, label %369

367: ; preds = %361
 %368 = or disjoint i8 %364, 32
 store i8 %368, ptr %363, align 1
 br label %369

369: ; preds = %367, %361
 %370 = add i64 %362, 1
 %371 = icmp eq i64 %370, %356
 br i1 %371, label %372, label %361

372: ; preds = %369, %354
 %373 = tail call ptr @strstr(ptr dereferenceable(1) %358, ptr dereferenceable(1) @.nvnet.str.20)
 %374 = icmp eq ptr %373, null
 %375 = select i1 %374, i32 %264, i32 1
 tail call void @free(ptr %358)
 br label %376

376: ; preds = %372, %351, %348
 %377 = phi i32 [ %375, %372 ], [ %264, %351 ], [ %264, %348 ]
 tail call void @free(ptr %300)
 br label %378

378: ; preds = %293, %285, %376
 %379 = phi ptr [ %349, %376 ], [ %265, %285 ], [ %265, %293 ]
 %380 = phi i32 [ %377, %376 ], [ %264, %285 ], [ %264, %293 ]
 %381 = icmp ult i64 %286, %168
 br i1 %381, label %262, label %382

382: ; preds = %378
 %383 = icmp eq i32 %380, 0
 tail call void @free(ptr %170)
 br i1 %383, label %489, label %384

384: ; preds = %382
 %385 = add i64 %175, 1
 %386 = tail call ptr @malloc(i64 %385)
 %387 = getelementptr i8, ptr %157, i64 6
 br label %388

388: ; preds = %481, %384
 %389 = phi i64 [ 0, %384 ], [ %483, %481 ]
 %390 = phi i64 [ 0, %384 ], [ %484, %481 ]
 %391 = icmp ult i64 %390, %175
 br i1 %391, label %392, label %485

392: ; preds = %388
 %393 = add i64 %390, 1
 %394 = icmp ult i64 %393, %175
 br i1 %394, label %395, label %481

395: ; preds = %392, %407
 %396 = phi i64 [ %410, %407 ], [ %390, %392 ]
 %397 = phi i1 [ %409, %407 ], [ %394, %392 ]
 %398 = phi i64 [ %408, %407 ], [ %393, %392 ]
 %399 = phi i64 [ %398, %407 ], [ %390, %392 ]
 %400 = getelementptr inbounds i8, ptr %172, i64 %399
 %401 = load i8, ptr %400, align 1
 %402 = icmp eq i8 %401, 13
 br i1 %402, label %403, label %407

403: ; preds = %395
 %404 = getelementptr inbounds i8, ptr %172, i64 %398
 %405 = load i8, ptr %404, align 1
 %406 = icmp eq i8 %405, 10
 br i1 %406, label %411, label %407

407: ; preds = %395, %403
 %408 = add i64 %398, 1
 %409 = icmp ult i64 %408, %175
 %410 = add i64 %396, 1
 br i1 %409, label %395, label %481

411: ; preds = %403
 br i1 %397, label %412, label %481

412: ; preds = %411
 %413 = icmp ult i64 %390, %399
 br i1 %413, label %414, label %422

414: ; preds = %412, %419
 %415 = phi i64 [ %420, %419 ], [ %390, %412 ]
 %416 = getelementptr inbounds i8, ptr %172, i64 %415
 %417 = load i8, ptr %416, align 1
 %418 = icmp eq i8 %417, 59
 br i1 %418, label %422, label %419

419: ; preds = %414
 %420 = add i64 %415, 1
 %421 = icmp eq i64 %420, %396
 br i1 %421, label %422, label %414

422: ; preds = %414, %419, %412
 %423 = phi i64 [ %390, %412 ], [ %415, %414 ], [ %396, %419 ]
 %424 = icmp ult i64 %390, %423
 br i1 %424, label %425, label %433

425: ; preds = %422, %430
 %426 = phi i64 [ %431, %430 ], [ %390, %422 ]
 %427 = getelementptr inbounds i8, ptr %172, i64 %426
 %428 = load i8, ptr %427, align 1
 %429 = icmp eq i8 %428, 32
 br i1 %429, label %430, label %433

430: ; preds = %425
 %431 = add i64 %426, 1
 %432 = icmp eq i64 %431, %423
 br i1 %432, label %433, label %425

433: ; preds = %425, %430, %422
 %434 = phi i64 [ %390, %422 ], [ %426, %425 ], [ %423, %430 ]
 %435 = getelementptr inbounds i8, ptr %172, i64 %434
 %436 = sub i64 %423, %434
 %437 = icmp eq i64 %423, %434
 br i1 %437, label %469, label %438

438: ; preds = %433, %459
 %439 = phi i64 [ %462, %459 ], [ 0, %433 ]
 %440 = phi i64 [ %463, %459 ], [ 0, %433 ]
 %441 = phi i32 [ %460, %459 ], [ 0, %433 ]
 %442 = getelementptr inbounds i8, ptr %435, i64 %440
 %443 = load i8, ptr %442, align 1
 %444 = sext i8 %443 to i64
 %445 = add i8 %443, -48
 %446 = icmp ult i8 %445, 10
 br i1 %446, label %453, label %447

447: ; preds = %438
 %448 = add i8 %443, -97
 %449 = icmp ult i8 %448, 6
 br i1 %449, label %453, label %450

450: ; preds = %447
 %451 = add i8 %443, -65
 %452 = icmp ult i8 %451, 6
 br i1 %452, label %453, label %459

453: ; preds = %450, %447, %438
 %454 = phi i64 [ 4294967248, %438 ], [ 4294967209, %447 ], [ 4294967241, %450 ]
 %455 = add i64 %454, %444
 %456 = shl i64 %439, 4
 %457 = and i64 %455, 4294967295
 %458 = add i64 %456, %457
 br label %459

459: ; preds = %453, %450
 %460 = phi i32 [ 1, %453 ], [ %441, %450 ]
 %461 = phi i1 [ false, %453 ], [ true, %450 ]
 %462 = phi i64 [ %458, %453 ], [ %439, %450 ]
 %463 = add i64 %440, 1
 %464 = icmp eq i64 %463, %436
 %465 = select i1 %461, i1 true, i1 %464
 br i1 %465, label %466, label %438

466: ; preds = %459
 %467 = icmp eq i32 %460, 0
 %468 = select i1 %467, i64 0, i64 %462
 br label %469

469: ; preds = %433, %466
 %470 = phi i64 [ 0, %433 ], [ %468, %466 ]
 %471 = icmp eq i64 %470, 0
 br i1 %471, label %481, label %472

472: ; preds = %469
 %473 = add i64 %399, 2
 %474 = add i64 %470, %473
 %475 = tail call i64 @llvm.umin.i64(i64 %474, i64 %175)
 %476 = getelementptr inbounds i8, ptr %386, i64 %389
 %477 = getelementptr i8, ptr %387, i64 %399
 %478 = sub i64 %475, %473
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %476, ptr align 1 %477, i64 %478, i1 false)
 %479 = add i64 %478, %389
 %480 = add i64 %475, 2
 br label %481

481: ; preds = %407, %392, %472, %469, %411
 %482 = phi i1 [ false, %411 ], [ true, %472 ], [ false, %469 ], [ false, %392 ], [ false, %407 ]
 %483 = phi i64 [ %389, %411 ], [ %479, %472 ], [ %389, %469 ], [ %389, %392 ], [ %389, %407 ]
 %484 = phi i64 [ %390, %411 ], [ %480, %472 ], [ %390, %469 ], [ %390, %392 ], [ %390, %407 ]
 br i1 %482, label %388, label %485

485: ; preds = %481, %388
 %486 = phi i64 [ %483, %481 ], [ %389, %388 ]
 %487 = getelementptr inbounds i8, ptr %386, i64 %486
 br label %493

488: ; preds = %257
 tail call void @free(ptr %170)
 br label %489

489: ; preds = %488, %382
 %490 = add i64 %175, 1
 %491 = tail call ptr @malloc(i64 %490)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %491, ptr align 1 %172, i64 %175, i1 false)
 %492 = getelementptr inbounds i8, ptr %491, i64 %175
 br label %493

493: ; preds = %489, %485
 %494 = phi ptr [ %492, %489 ], [ %487, %485 ]
 %495 = phi ptr [ %491, %489 ], [ %386, %485 ]
 store i8 0, ptr %494, align 1
 store ptr %495, ptr @nv_hbody, align 8
 br label %496

496: ; preds = %163, %159, %17, %493, %103
 %497 = phi ptr [ %119, %493 ], [ %21, %103 ], [ %21, %17 ], [ %119, %159 ], [ %119, %163 ]
 %498 = phi i64 [ 0, %493 ], [ -1, %103 ], [ -1, %17 ], [ -1, %159 ], [ -1, %163 ]
 tail call void @free(ptr %497)
 ret i64 %498
}

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: memory(argmem: read)

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define i64 @nv_http_code() {
 %1 = load i64, ptr @nv_hcode, align 8
 ret i64 %1
}

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define ptr @nv_http_loc() {
 %1 = load ptr, ptr @nv_hloc, align 8
 %2 = icmp eq ptr %1, null
 %3 = select i1 %2, ptr @.nvnet.str.10, ptr %1
 ret ptr %3
}

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define ptr @nv_http_stat() {
 %1 = load ptr, ptr @nv_hstat, align 8
 %2 = icmp eq ptr %1, null
 %3 = select i1 %2, ptr @.nvnet.str.10, ptr %1
 ret ptr %3
}

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define ptr @nv_http_body() {
 %1 = load ptr, ptr @nv_hbody, align 8
 %2 = icmp eq ptr %1, null
 %3 = select i1 %2, ptr @.nvnet.str.10, ptr %1
 ret ptr %3
}

; Function Attrs: 
define i64 @nv_curl(ptr %0, ptr %1, ptr %2) {
 %4 = alloca [2 x i32], align 4
 %5 = alloca [2 x i32], align 4
 %6 = alloca [12 x ptr], align 16
 %7 = alloca i32, align 4
 call void @llvm.lifetime.start.p0(i64 8, ptr %4)
 call void @llvm.lifetime.start.p0(i64 8, ptr %5)
 %8 = call i32 @pipe(ptr %4)
 %9 = icmp slt i32 %8, 0
 br i1 %9, label %133, label %10

10: ; preds = %3
 %11 = call i32 @pipe(ptr %5)
 %12 = icmp slt i32 %11, 0
 br i1 %12, label %133, label %13

13: ; preds = %10
 %14 = call i32 @fork()
 %15 = icmp slt i32 %14, 0
 br i1 %15, label %133, label %16

16: ; preds = %13
 %17 = icmp eq i32 %14, 0
 %18 = getelementptr inbounds [2 x i32], ptr %4, i64 0, i64 1
 %19 = load i32, ptr %18, align 4
 %20 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 1
 br i1 %17, label %21, label %46

21: ; preds = %16
 %22 = call i32 @dup2(i32 %19, i32 1)
 %23 = load i32, ptr %20, align 4
 %24 = call i32 @dup2(i32 %23, i32 2)
 %25 = load i32, ptr %4, align 4
 %26 = call i32 @close(i32 %25)
 %27 = load i32, ptr %5, align 4
 %28 = call i32 @close(i32 %27)
 call void @llvm.lifetime.start.p0(i64 96, ptr %6)
 store ptr @.nvnet.str.21, ptr %6, align 16
 %29 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 1
 store ptr @.nvnet.str.22, ptr %29, align 8
 %30 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 2
 store ptr @.nvnet.str.23, ptr %30, align 16
 %31 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 3
 store ptr @.nvnet.str.24, ptr %31, align 8
 %32 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 4
 store ptr @.nvnet.str.25, ptr %32, align 16
 %33 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 5
 store ptr %0, ptr %33, align 8
 %34 = icmp eq ptr %2, null
 br i1 %34, label %38, label %35

35: ; preds = %21
 %36 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 6
 store ptr @.nvnet.str.26, ptr %36, align 16
 %37 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 7
 store ptr %2, ptr %37, align 8
 br label %38

38: ; preds = %35, %21
 %39 = phi i32 [ 8, %35 ], [ 6, %21 ]
 %40 = or disjoint i32 %39, 1
 %41 = zext nneg i32 %39 to i64
 %42 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 %41
 store ptr %1, ptr %42, align 16
 %43 = zext nneg i32 %40 to i64
 %44 = getelementptr inbounds [12 x ptr], ptr %6, i64 0, i64 %43
 store ptr null, ptr %44, align 8
 %45 = call i32 @execvp(ptr @.nvnet.str.21, ptr %6)
 call void @_exit(i32 127)
 unreachable

46: ; preds = %16
 %47 = call i32 @close(i32 %19)
 %48 = load i32, ptr %20, align 4
 %49 = call i32 @close(i32 %48)
 %50 = load i32, ptr %4, align 4
 %51 = call dereferenceable_or_null(4097) ptr @malloc(i64 4097)
 br label %52

52: ; preds = %61, %46
 %53 = phi i64 [ 0, %46 ], [ %69, %61 ]
 %54 = phi ptr [ %51, %46 ], [ %62, %61 ]
 %55 = phi i64 [ 4096, %46 ], [ %63, %61 ]
 %56 = icmp eq i64 %53, %55
 br i1 %56, label %57, label %61

57: ; preds = %52
 %58 = shl i64 %55, 1
 %59 = or disjoint i64 %58, 1
 %60 = call ptr @realloc(ptr %54, i64 %59)
 br label %61

61: ; preds = %57, %52
 %62 = phi ptr [ %60, %57 ], [ %54, %52 ]
 %63 = phi i64 [ %58, %57 ], [ %55, %52 ]
 %64 = getelementptr inbounds i8, ptr %62, i64 %53
 %65 = sub i64 %63, %53
 %66 = call i64 @read(i32 %50, ptr %64, i64 %65)
 %67 = icmp slt i64 %66, 1
 %68 = select i1 %67, i64 0, i64 %66
 %69 = add i64 %68, %53
 br i1 %67, label %70, label %52

70: ; preds = %61
 %71 = getelementptr inbounds i8, ptr %62, i64 %69
 store i8 0, ptr %71, align 1
 %72 = load i32, ptr %5, align 4
 %73 = call dereferenceable_or_null(4097) ptr @malloc(i64 4097)
 br label %74

74: ; preds = %83, %70
 %75 = phi i64 [ 0, %70 ], [ %91, %83 ]
 %76 = phi ptr [ %73, %70 ], [ %84, %83 ]
 %77 = phi i64 [ 4096, %70 ], [ %85, %83 ]
 %78 = icmp eq i64 %75, %77
 br i1 %78, label %79, label %83

79: ; preds = %74
 %80 = shl i64 %77, 1
 %81 = or disjoint i64 %80, 1
 %82 = call ptr @realloc(ptr %76, i64 %81)
 br label %83

83: ; preds = %79, %74
 %84 = phi ptr [ %82, %79 ], [ %76, %74 ]
 %85 = phi i64 [ %80, %79 ], [ %77, %74 ]
 %86 = getelementptr inbounds i8, ptr %84, i64 %75
 %87 = sub i64 %85, %75
 %88 = call i64 @read(i32 %72, ptr %86, i64 %87)
 %89 = icmp slt i64 %88, 1
 %90 = select i1 %89, i64 0, i64 %88
 %91 = add i64 %90, %75
 br i1 %89, label %92, label %74

92: ; preds = %83
 %93 = getelementptr inbounds i8, ptr %84, i64 %91
 store i8 0, ptr %93, align 1
 %94 = load i32, ptr %4, align 4
 %95 = call i32 @close(i32 %94)
 %96 = load i32, ptr %5, align 4
 %97 = call i32 @close(i32 %96)
 call void @llvm.lifetime.start.p0(i64 4, ptr %7)
 store i32 0, ptr %7, align 4
 %98 = call i32 @waitpid(i32 %14, ptr %7, i32 0)
 %99 = load i32, ptr %7, align 4
 %100 = and i32 %99, 65280
 %101 = icmp eq i32 %100, 32512
 br i1 %101, label %131, label %102

102: ; preds = %92
 %103 = icmp eq i32 %99, 0
 br i1 %103, label %130, label %104

104: ; preds = %102
 %105 = icmp eq i64 %91, 0
 br i1 %105, label %113, label %106

106: ; preds = %104, %110
 %107 = phi i64 [ %111, %110 ], [ 0, %104 ]
 %108 = getelementptr inbounds i8, ptr %84, i64 %107
 %109 = load i8, ptr %108, align 1
 switch i8 %109, label %113 [
 i8 32, label %110
 i8 10, label %110
 i8 13, label %110
 i8 9, label %110
 ]

110: ; preds = %106, %106, %106, %106
 %111 = add i64 %107, 1
 %112 = icmp eq i64 %111, %91
 br i1 %112, label %113, label %106

113: ; preds = %110, %106, %104
 %114 = phi i64 [ 0, %104 ], [ %91, %110 ], [ %107, %106 ]
 %115 = getelementptr i8, ptr %84, i64 -1
 %116 = icmp ugt i64 %91, %114
 br i1 %116, label %117, label %124

117: ; preds = %113, %121
 %118 = phi i64 [ %122, %121 ], [ %91, %113 ]
 %119 = getelementptr i8, ptr %115, i64 %118
 %120 = load i8, ptr %119, align 1
 switch i8 %120, label %124 [
 i8 32, label %121
 i8 10, label %121
 i8 13, label %121
 i8 9, label %121
 ]

121: ; preds = %117, %117, %117, %117
 %122 = add i64 %118, -1
 %123 = icmp ugt i64 %122, %114
 br i1 %123, label %117, label %124

124: ; preds = %121, %117, %113
 %125 = phi i64 [ %91, %113 ], [ %114, %121 ], [ %118, %117 ]
 store i8 0, ptr @nv_nerr, align 16
 %126 = sub i64 %125, %114
 %127 = call i64 @llvm.umin.i64(i64 %126, i64 560)
 %128 = getelementptr inbounds i8, ptr %84, i64 %114
 call void @llvm.memcpy.p0.p0.i64(ptr align 16 @nv_nerr, ptr align 1 %128, i64 %127, i1 false)
 %129 = getelementptr inbounds [600 x i8], ptr @nv_nerr, i64 0, i64 %127
 store i8 0, ptr %129, align 1
 br label %131

130: ; preds = %102
 store ptr %62, ptr @nv_hbody, align 8
 br label %131

131: ; preds = %92, %130, %124
 %132 = phi i64 [ 1, %124 ], [ 0, %130 ], [ 2, %92 ]
 call void @llvm.lifetime.end.p0(i64 4, ptr %7)
 br label %133

133: ; preds = %131, %13, %3, %10
 %134 = phi i64 [ 2, %10 ], [ 2, %3 ], [ %132, %131 ], [ 2, %13 ]
 call void @llvm.lifetime.end.p0(i64 8, ptr %5)
 call void @llvm.lifetime.end.p0(i64 8, ptr %4)
 ret i64 %134
}

declare i32 @pipe(ptr ) 

; Function Attrs: 
declare i32 @fork() 

declare i32 @dup2(i32 , i32 ) 

; Function Attrs: 
declare i32 @execvp(ptr , ptr ) 

; Function Attrs: 
declare void @_exit(i32 ) 

declare i32 @waitpid(i32 , ptr , i32 ) 

; Function Attrs: 
define i64 @nv_http_do_f(ptr %0, ptr %1, ptr %2, ptr %3, ptr %4, i64 %5) {
 %7 = icmp eq i64 %5, 0
 %8 = select i1 %7, ptr null, ptr %4
 %9 = tail call i64 @nv_http_do(ptr %0, ptr %1, ptr %2, ptr %3, ptr %8)
 ret i64 %9
}

; Function Attrs: 
define i64 @nv_curl_f(ptr %0, ptr %1, ptr %2, i64 %3) {
 %5 = icmp eq i64 %3, 0
 %6 = select i1 %5, ptr null, ptr %2
 %7 = tail call i64 @nv_curl(ptr %0, ptr %1, ptr %6)
 ret i64 %7
}

declare ptr @gethostbyname(ptr ) 

; Function Attrs: 

; Function Attrs: nocallback memory(none)
declare i64 @llvm.umin.i64(i64, i64)

; Function Attrs: memory(argmem: read)
declare i32 @bcmp(ptr , ptr , i64) 

; Function Attrs: nocallback memory(none)

; Function Attrs: nocallback memory(none)
declare i64 @llvm.umax.i64(i64, i64)




; ---- nvthr (source: runtime/nvthr.c)

%struct.NvTask = type { i64, ptr, ptr, ptr, i64, i64, i64, i64, ptr }
%struct.NvChan = type { [128 x i8], [128 x i8], ptr, ptr, i64, i64 }
%struct.NvItem = type { ptr, ptr }
%struct.timespec = type { i64, i64 }
%struct.timeval = type { i64, i64 }
%struct.NvShared = type { [128 x i8], ptr, [8 x i8] }

@nv_cur = internal thread_local global ptr null, align 8
@.nvthr.str = private constant [41 x i8] c"the computer could not start another job\00", align 1
@.nvthr.str.1 = private constant [15 x i8] c"unknown reason\00", align 1

; Function Attrs: 
define void @nv_thread_crash(ptr %0) {
 %2 = tail call align 8 ptr @llvm.threadlocal.address.p0(ptr align 8 @nv_cur)
 %3 = load ptr, ptr %2, align 8
 %4 = icmp eq ptr %3, null
 br i1 %4, label %5, label %6

5: ; preds = %1
 ret void

6: ; preds = %1
 %7 = tail call ptr @strdup(ptr %0)
 %8 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 8
 store ptr %7, ptr %8, align 8
 %9 = load ptr, ptr %2, align 8
 %10 = getelementptr inbounds %struct.NvTask, ptr %9, i64 0, i32 6
 store i64 1, ptr %10, align 8
 %11 = load ptr, ptr %2, align 8
 %12 = getelementptr inbounds %struct.NvTask, ptr %11, i64 0, i32 4
 store volatile i64 1, ptr %12, align 8
 tail call void @pthread_exit(ptr null)
 unreachable
}

; Function Attrs: nocallback memory(none)
declare ptr @llvm.threadlocal.address.p0(ptr )

; Function Attrs: memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: 
declare void @pthread_exit(ptr ) 

; Function Attrs: 
define ptr @nv_task_start(ptr %0, ptr %1) {
 tail call void @nv_gc_disable()
 %3 = tail call dereferenceable_or_null(72) ptr @calloc(i64 1, i64 72)
 %4 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 1
 store ptr %0, ptr %4, align 8
 %5 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 2
 store ptr %1, ptr %5, align 8
 %6 = tail call i32 @pthread_create(ptr %3, ptr null, ptr @nv_thr_main, ptr %3)
 %7 = icmp eq i32 %6, 0
 br i1 %7, label %8, label %10

8: ; preds = %2
 %9 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 7
 store i64 1, ptr %9, align 8
 br label %15

10: ; preds = %2
 %11 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 6
 store i64 1, ptr %11, align 8
 %12 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 4
 store volatile i64 1, ptr %12, align 8
 %13 = tail call dereferenceable_or_null(41) ptr @strdup(ptr @.nvthr.str)
 %14 = getelementptr inbounds %struct.NvTask, ptr %3, i64 0, i32 8
 store ptr %13, ptr %14, align 8
 br label %15

15: ; preds = %10, %8
 ret ptr %3
}


; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)
declare ptr @calloc(i64 , i64 ) 

; Function Attrs: 
declare i32 @pthread_create(ptr , ptr , ptr , ptr ) 

; Function Attrs: 
define internal ptr @nv_thr_main(ptr %0) {
 %2 = tail call align 8 ptr @llvm.threadlocal.address.p0(ptr align 8 @nv_cur)
 store ptr %0, ptr %2, align 8
 %3 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 1
 %4 = load ptr, ptr %3, align 8
 %5 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 2
 %6 = load ptr, ptr %5, align 8
 %7 = tail call ptr %4(ptr %6)
 %8 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 3
 store ptr %7, ptr %8, align 8
 %9 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 4
 store volatile i64 1, ptr %9, align 8
 ret ptr null
}

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: 
define i64 @nv_task_wait(ptr %0) {
 %2 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 5
 %3 = load i64, ptr %2, align 8
 %4 = icmp eq i64 %3, 0
 br i1 %4, label %5, label %17

5: ; preds = %1
 store i64 1, ptr %2, align 8
 %6 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 7
 %7 = load i64, ptr %6, align 8
 %8 = icmp eq i64 %7, 0
 br i1 %8, label %12, label %9

9: ; preds = %5
 %10 = load i64, ptr %0, align 8
 %11 = tail call i32 @pthread_join(i64 %10, ptr null)
 br label %12

12: ; preds = %9, %5
 %13 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 6
 %14 = load i64, ptr %13, align 8
 %15 = icmp ne i64 %14, 0
 %16 = zext i1 %15 to i64
 br label %17

17: ; preds = %1, %12
 %18 = phi i64 [ %16, %12 ], [ 2, %1 ]
 ret i64 %18
}

declare i32 @pthread_join(i64 , ptr ) 

; Function Attrs: memory(argmem: read)
define ptr @nv_task_res(ptr %0) {
 %2 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 3
 %3 = load ptr, ptr %2, align 8
 ret ptr %3
}

; Function Attrs: memory(argmem: read)
define ptr @nv_task_msg(ptr %0) {
 %2 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 8
 %3 = load ptr, ptr %2, align 8
 %4 = icmp eq ptr %3, null
 %5 = select i1 %4, ptr @.nvthr.str.1, ptr %3
 ret ptr %5
}

; Function Attrs: memory(argmem: readwrite, inaccessiblemem: readwrite)
define i64 @nv_task_is_done(ptr %0) {
 %2 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 5
 %3 = load i64, ptr %2, align 8
 %4 = icmp eq i64 %3, 0
 br i1 %4, label %5, label %10

5: ; preds = %1
 %6 = getelementptr inbounds %struct.NvTask, ptr %0, i64 0, i32 4
 %7 = load volatile i64, ptr %6, align 8
 %8 = icmp ne i64 %7, 0
 %9 = zext i1 %8 to i64
 br label %10

10: ; preds = %1, %5
 %11 = phi i64 [ %9, %5 ], [ 1, %1 ]
 ret i64 %11
}

; Function Attrs: 
define i64 @nv_cpus() {
 %1 = tail call i64 @sysconf(i32 84)
 %2 = tail call i64 @llvm.smax.i64(i64 %1, i64 1)
 ret i64 %2
}

; Function Attrs: 
declare i64 @sysconf(i32 ) 

; Function Attrs: 
define ptr @nv_chan_new() {
 tail call void @nv_gc_disable()
 %1 = tail call dereferenceable_or_null(288) ptr @calloc(i64 1, i64 288)
 %2 = tail call i32 @pthread_mutex_init(ptr %1, ptr null)
 %3 = getelementptr inbounds %struct.NvChan, ptr %1, i64 0, i32 1
 %4 = tail call i32 @pthread_cond_init(ptr %3, ptr null)
 ret ptr %1
}

; Function Attrs: 
declare i32 @pthread_mutex_init(ptr , ptr ) 

; Function Attrs: 
declare i32 @pthread_cond_init(ptr , ptr ) 

; Function Attrs: 
define i64 @nv_chan_send(ptr %0, ptr %1) {
 %3 = tail call i32 @pthread_mutex_lock(ptr %0)
 %4 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 5
 %5 = load i64, ptr %4, align 8
 %6 = icmp eq i64 %5, 0
 br i1 %6, label %7, label %23

7: ; preds = %2
 %8 = tail call dereferenceable_or_null(16) ptr @malloc(i64 16)
 store ptr %1, ptr %8, align 8
 %9 = getelementptr inbounds %struct.NvItem, ptr %8, i64 0, i32 1
 store ptr null, ptr %9, align 8
 %10 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 3
 %11 = load ptr, ptr %10, align 8
 %12 = icmp eq ptr %11, null
 br i1 %12, label %15, label %13

13: ; preds = %7
 %14 = getelementptr inbounds %struct.NvItem, ptr %11, i64 0, i32 1
 store ptr %8, ptr %14, align 8
 br label %17

15: ; preds = %7
 %16 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 2
 store ptr %8, ptr %16, align 16
 br label %17

17: ; preds = %15, %13
 store ptr %8, ptr %10, align 8
 %18 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 4
 %19 = load i64, ptr %18, align 16
 %20 = add i64 %19, 1
 store i64 %20, ptr %18, align 16
 %21 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 1
 %22 = tail call i32 @pthread_cond_signal(ptr %21)
 br label %23

23: ; preds = %2, %17
 %24 = phi i64 [ 0, %17 ], [ -1, %2 ]
 %25 = tail call i32 @pthread_mutex_unlock(ptr %0)
 ret i64 %24
}

; Function Attrs: 
declare i32 @pthread_mutex_lock(ptr ) 

; Function Attrs: 
declare i32 @pthread_mutex_unlock(ptr ) 

; Function Attrs: allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: 
declare i32 @pthread_cond_signal(ptr ) 

; Function Attrs: 
define ptr @nv_chan_recv(ptr %0, i64 %1, double %2) {
 %4 = alloca %struct.timespec, align 8
 %5 = alloca %struct.timeval, align 8
 %6 = tail call i32 @pthread_mutex_lock(ptr %0)
 call void @llvm.lifetime.start.p0(i64 16, ptr %4)
 %7 = icmp eq i64 %1, 2
 br i1 %7, label %8, label %29

8: ; preds = %3
 call void @llvm.lifetime.start.p0(i64 16, ptr %5)
 %9 = call i32 @gettimeofday(ptr %5, ptr null)
 %10 = load i64, ptr %5, align 8
 store i64 %10, ptr %4, align 8
 %11 = getelementptr inbounds %struct.timeval, ptr %5, i64 0, i32 1
 %12 = load i64, ptr %11, align 8
 %13 = mul i64 %12, 1000
 %14 = getelementptr inbounds %struct.timespec, ptr %4, i64 0, i32 1
 store i64 %13, ptr %14, align 8
 %15 = fcmp olt double %2, 0.000000e+00
 %16 = select i1 %15, double 0.000000e+00, double %2
 %17 = fptosi double %16 to i64
 %18 = sitofp i64 %17 to double
 %19 = add i64 %10, %17
 store i64 %19, ptr %4, align 8
 %20 = fsub double %16, %18
 %21 = fmul double %20, 1.000000e+09
 %22 = fptosi double %21 to i64
 %23 = add i64 %13, %22
 store i64 %23, ptr %14, align 8
 %24 = icmp sgt i64 %23, 999999999
 br i1 %24, label %25, label %28

25: ; preds = %8
 %26 = add i64 %19, 1
 store i64 %26, ptr %4, align 8
 %27 = add i64 %23, -1000000000
 store i64 %27, ptr %14, align 8
 br label %28

28: ; preds = %25, %8
 call void @llvm.lifetime.end.p0(i64 16, ptr %5)
 br label %29

29: ; preds = %28, %3
 %30 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 2
 %31 = icmp eq i64 %1, 1
 %32 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 3
 %33 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 4
 %34 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 5
 %35 = icmp eq i64 %1, 0
 %36 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 1
 %37 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 1
 br label %38

38: ; preds = %63, %29
 %39 = load ptr, ptr %30, align 16
 %40 = icmp eq ptr %39, null
 br i1 %40, label %50, label %41

41: ; preds = %38
 %42 = getelementptr inbounds %struct.NvItem, ptr %39, i64 0, i32 1
 %43 = load ptr, ptr %42, align 8
 store ptr %43, ptr %30, align 16
 %44 = icmp eq ptr %43, null
 br i1 %44, label %45, label %46

45: ; preds = %41
 store ptr null, ptr %32, align 8
 br label %46

46: ; preds = %45, %41
 %47 = load i64, ptr %33, align 16
 %48 = add i64 %47, -1
 store i64 %48, ptr %33, align 16
 %49 = load ptr, ptr %39, align 8
 call void @free(ptr %39)
 br label %50

50: ; preds = %38, %46
 %51 = phi ptr [ %49, %46 ], [ null, %38 ]
 %52 = icmp ne ptr %51, null
 %53 = or i1 %31, %52
 br i1 %53, label %78, label %54

54: ; preds = %50
 %55 = load i64, ptr %34, align 8
 %56 = icmp eq i64 %55, 0
 br i1 %56, label %57, label %78

57: ; preds = %54
 br i1 %35, label %58, label %60

58: ; preds = %57
 %59 = call i32 @pthread_cond_wait(ptr %37, ptr %0)
 br label %63

60: ; preds = %57
 %61 = call i32 @pthread_cond_timedwait(ptr %36, ptr %0, ptr %4)
 %62 = icmp eq i32 %61, 0
 br i1 %62, label %63, label %64

63: ; preds = %60, %58
 br label %38

64: ; preds = %60
 %65 = load ptr, ptr %30, align 16
 %66 = icmp eq ptr %65, null
 br i1 %66, label %78, label %67

67: ; preds = %64
 %68 = getelementptr inbounds %struct.NvItem, ptr %65, i64 0, i32 1
 %69 = load ptr, ptr %68, align 8
 store ptr %69, ptr %30, align 16
 %70 = icmp eq ptr %69, null
 br i1 %70, label %71, label %73

71: ; preds = %67
 %72 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 3
 store ptr null, ptr %72, align 8
 br label %73

73: ; preds = %71, %67
 %74 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 4
 %75 = load i64, ptr %74, align 16
 %76 = add i64 %75, -1
 store i64 %76, ptr %74, align 16
 %77 = load ptr, ptr %65, align 8
 call void @free(ptr %65)
 br label %78

78: ; preds = %54, %50, %73, %64
 %79 = phi ptr [ %77, %73 ], [ null, %64 ], [ %51, %50 ], [ null, %54 ]
 %80 = call i32 @pthread_mutex_unlock(ptr %0)
 call void @llvm.lifetime.end.p0(i64 16, ptr %4)
 ret ptr %79
}

; Function Attrs: 
declare i32 @gettimeofday(ptr , ptr ) 

declare i32 @pthread_cond_wait(ptr , ptr ) 

declare i32 @pthread_cond_timedwait(ptr , ptr , ptr ) 

; Function Attrs: 
define void @nv_chan_close(ptr %0) {
 %2 = tail call i32 @pthread_mutex_lock(ptr %0)
 %3 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 5
 store i64 1, ptr %3, align 8
 %4 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 1
 %5 = tail call i32 @pthread_cond_broadcast(ptr %4)
 %6 = tail call i32 @pthread_mutex_unlock(ptr %0)
 ret void
}

; Function Attrs: 
declare i32 @pthread_cond_broadcast(ptr ) 

; Function Attrs: 
define i64 @nv_chan_len(ptr %0) {
 %2 = tail call i32 @pthread_mutex_lock(ptr %0)
 %3 = getelementptr inbounds %struct.NvChan, ptr %0, i64 0, i32 4
 %4 = load i64, ptr %3, align 16
 %5 = tail call i32 @pthread_mutex_unlock(ptr %0)
 ret i64 %4
}

; Function Attrs: 
define ptr @nv_shared_new(ptr %0) {
 tail call void @nv_gc_disable()
 %2 = tail call dereferenceable_or_null(144) ptr @calloc(i64 1, i64 144)
 %3 = tail call i32 @pthread_mutex_init(ptr %2, ptr null)
 %4 = getelementptr inbounds %struct.NvShared, ptr %2, i64 0, i32 1
 store ptr %0, ptr %4, align 16
 ret ptr %2
}

; Function Attrs: 
define ptr @nv_shared_lock(ptr %0) {
 %2 = tail call i32 @pthread_mutex_lock(ptr %0)
 %3 = getelementptr inbounds %struct.NvShared, ptr %0, i64 0, i32 1
 %4 = load ptr, ptr %3, align 16
 ret ptr %4
}

; Function Attrs: 
define void @nv_shared_unlock(ptr %0) {
 %2 = tail call i32 @pthread_mutex_unlock(ptr %0)
 ret void
}

; Function Attrs: allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: nocallback memory(none)




; ---- nvproc (source: runtime/nvproc.c)

%struct.pollfd = type { i32, i16, i16 }
%struct.stat = type { i64, i64, i64, i32, i32, i32, i32, i64, i64, i64, i64, %struct.timespec, %struct.timespec, %struct.timespec, [3 x i64] }

@nv_pout = internal global ptr null, align 8
@.nvproc.str = private constant [1 x i8] zeroinitializer, align 1
@nv_perr = internal global ptr null, align 8
@nv_pwhy = internal global [512 x i8] zeroinitializer, align 16
@.nvproc.str.1 = private constant [59 x i8] c"cannot run '%s': the computer has no room for another pipe\00", align 1
@.nvproc.str.2 = private constant [49 x i8] c"cannot run '%s': the computer could not start it\00", align 1
@.nvproc.str.3 = private constant [10 x i8] c"/dev/null\00", align 1
@.nvproc.str.4 = private constant [26 x i8] c"'%s' stopped with code %d\00", align 1
@.nvproc.str.5 = private constant [35 x i8] c"cannot run '%s': it does not exist\00", align 1
@.nvproc.str.6 = private constant [31 x i8] c"cannot run '%s': no permission\00", align 1
@.nvproc.str.7 = private constant [5 x i8] c"PATH\00", align 1
@.nvproc.str.8 = private constant [14 x i8] c"/usr/bin:/bin\00", align 1

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define ptr @nv_proc_out() {
 %1 = load ptr, ptr @nv_pout, align 8
 %2 = icmp eq ptr %1, null
 %3 = select i1 %2, ptr @.nvproc.str, ptr %1
 ret ptr %3
}

; Function Attrs: memory(read, argmem: none, inaccessiblemem: none)
define ptr @nv_proc_err() {
 %1 = load ptr, ptr @nv_perr, align 8
 %2 = icmp eq ptr %1, null
 %3 = select i1 %2, ptr @.nvproc.str, ptr %1
 ret ptr %3
}

; Function Attrs: memory(none)
define ptr @nv_proc_why() {
 ret ptr @nv_pwhy
}

; Function Attrs: 
define i64 @nv_proc_id() {
 %1 = tail call i32 @getpid()
 %2 = sext i32 %1 to i64
 ret i64 %2
}

; Function Attrs: 
declare i32 @getpid() 

; Function Attrs: 
define i64 @nv_proc_run(ptr %0, ptr %1) {
 %3 = alloca [2 x i32], align 4
 %4 = alloca [2 x i32], align 4
 %5 = alloca i32, align 4
 %6 = alloca [2 x %struct.pollfd], align 16
 %7 = alloca [4096 x i8], align 16
 %8 = alloca i32, align 4
 %9 = tail call fastcc i32 @nv_start_check(ptr %0)
 %10 = icmp slt i32 %9, 0
 br i1 %10, label %187, label %11

11: ; preds = %2
 call void @llvm.lifetime.start.p0(i64 8, ptr %3)
 call void @llvm.lifetime.start.p0(i64 8, ptr %4)
 %12 = call i32 @pipe(ptr %3)
 %13 = icmp slt i32 %12, 0
 br i1 %13, label %17, label %14

14: ; preds = %11
 %15 = call i32 @pipe(ptr %4)
 %16 = icmp slt i32 %15, 0
 br i1 %16, label %17, label %19

17: ; preds = %14, %11
 %18 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr dereferenceable(1) @nv_pwhy, i64 512, ptr @.nvproc.str.1, ptr %0)
 br label %185

19: ; preds = %14
 call void @llvm.lifetime.start.p0(i64 4, ptr %5)
 %20 = call fastcc ptr @nv_split_words(ptr %0, ptr %1, ptr %5)
 %21 = call i32 @fflush(ptr null)
 %22 = call i32 @fork()
 %23 = icmp slt i32 %22, 0
 br i1 %23, label %24, label %26

24: ; preds = %19
 %25 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr dereferenceable(1) @nv_pwhy, i64 512, ptr @.nvproc.str.2, ptr %0)
 br label %183

26: ; preds = %19
 %27 = icmp eq i32 %22, 0
 br i1 %27, label %28, label %50

28: ; preds = %26
 %29 = call i32 (ptr, i32, ...) @open(ptr @.nvproc.str.3, i32 0)
 %30 = icmp sgt i32 %29, -1
 br i1 %30, label %31, label %34

31: ; preds = %28
 %32 = call i32 @dup2(i32 %29, i32 0)
 %33 = call i32 @close(i32 %29)
 br label %34

34: ; preds = %31, %28
 %35 = getelementptr inbounds [2 x i32], ptr %3, i64 0, i64 1
 %36 = load i32, ptr %35, align 4
 %37 = call i32 @dup2(i32 %36, i32 1)
 %38 = getelementptr inbounds [2 x i32], ptr %4, i64 0, i64 1
 %39 = load i32, ptr %38, align 4
 %40 = call i32 @dup2(i32 %39, i32 2)
 %41 = load i32, ptr %3, align 4
 %42 = call i32 @close(i32 %41)
 %43 = load i32, ptr %4, align 4
 %44 = call i32 @close(i32 %43)
 %45 = load i32, ptr %35, align 4
 %46 = call i32 @close(i32 %45)
 %47 = load i32, ptr %38, align 4
 %48 = call i32 @close(i32 %47)
 %49 = call i32 @execvp(ptr %0, ptr %20)
 call void @_exit(i32 127)
 unreachable

50: ; preds = %26
 %51 = getelementptr inbounds [2 x i32], ptr %3, i64 0, i64 1
 %52 = load i32, ptr %51, align 4
 %53 = call i32 @close(i32 %52)
 %54 = getelementptr inbounds [2 x i32], ptr %4, i64 0, i64 1
 %55 = load i32, ptr %54, align 4
 %56 = call i32 @close(i32 %55)
 %57 = call dereferenceable_or_null(1) ptr @calloc(i64 1, i64 1)
 %58 = call dereferenceable_or_null(1) ptr @calloc(i64 1, i64 1)
 call void @llvm.lifetime.start.p0(i64 16, ptr %6)
 %59 = load i32, ptr %3, align 4
 store i32 %59, ptr %6, align 16
 %60 = getelementptr inbounds %struct.pollfd, ptr %6, i64 0, i32 1
 store i16 1, ptr %60, align 4
 %61 = load i32, ptr %4, align 4
 %62 = getelementptr inbounds [2 x %struct.pollfd], ptr %6, i64 0, i64 1
 store i32 %61, ptr %62, align 8
 %63 = getelementptr inbounds [2 x %struct.pollfd], ptr %6, i64 0, i64 1, i32 1
 store i16 1, ptr %63, align 4
 call void @llvm.lifetime.start.p0(i64 4096, ptr %7)
 %64 = getelementptr inbounds %struct.pollfd, ptr %6, i64 0, i32 2
 %65 = getelementptr inbounds [2 x %struct.pollfd], ptr %6, i64 0, i64 1, i32 2
 br label %68

66: ; preds = %127
 %67 = icmp sgt i32 %132, 0
 br i1 %67, label %68, label %137

68: ; preds = %50, %66
 %69 = phi ptr [ %57, %50 ], [ %134, %66 ]
 %70 = phi ptr [ %58, %50 ], [ %133, %66 ]
 %71 = phi i32 [ 2, %50 ], [ %132, %66 ]
 %72 = phi i64 [ 1, %50 ], [ %131, %66 ]
 %73 = phi i64 [ 0, %50 ], [ %130, %66 ]
 %74 = phi i64 [ 1, %50 ], [ %129, %66 ]
 %75 = phi i64 [ 0, %50 ], [ %128, %66 ]
 store i16 0, ptr %64, align 2
 store i16 0, ptr %65, align 2
 %76 = call i32 @poll(ptr %6, i64 2, i32 -1)
 %77 = icmp slt i32 %76, 0
 br i1 %77, label %137, label %78

78: ; preds = %68, %127
 %79 = phi i64 [ %135, %127 ], [ 0, %68 ]
 %80 = phi ptr [ %134, %127 ], [ %69, %68 ]
 %81 = phi ptr [ %133, %127 ], [ %70, %68 ]
 %82 = phi i32 [ %132, %127 ], [ %71, %68 ]
 %83 = phi i64 [ %131, %127 ], [ %72, %68 ]
 %84 = phi i64 [ %130, %127 ], [ %73, %68 ]
 %85 = phi i64 [ %129, %127 ], [ %74, %68 ]
 %86 = phi i64 [ %128, %127 ], [ %75, %68 ]
 %87 = getelementptr inbounds [2 x %struct.pollfd], ptr %6, i64 0, i64 %79
 %88 = load i32, ptr %87, align 8
 %89 = icmp slt i32 %88, 0
 br i1 %89, label %127, label %90

90: ; preds = %78
 %91 = getelementptr inbounds [2 x %struct.pollfd], ptr %6, i64 0, i64 %79, i32 2
 %92 = load i16, ptr %91, align 2
 %93 = icmp eq i16 %92, 0
 br i1 %93, label %127, label %94

94: ; preds = %90
 %95 = call i64 @read(i32 %88, ptr %7, i64 4096)
 %96 = icmp sgt i64 %95, 0
 br i1 %96, label %97, label %123

97: ; preds = %94
 %98 = icmp eq i64 %79, 0
 br i1 %98, label %99, label %111

99: ; preds = %97
 %100 = add i64 %95, %86
 %101 = icmp slt i64 %100, %85
 br i1 %101, label %106, label %102

102: ; preds = %99
 %103 = shl i64 %100, 1
 %104 = add i64 %103, 2
 %105 = call ptr @realloc(ptr %80, i64 %104)
 br label %106

106: ; preds = %99, %102
 %107 = phi i64 [ %85, %99 ], [ %104, %102 ]
 %108 = phi ptr [ %80, %99 ], [ %105, %102 ]
 %109 = getelementptr inbounds i8, ptr %108, i64 %86
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %109, ptr align 16 %7, i64 %95, i1 false)
 %110 = getelementptr inbounds i8, ptr %108, i64 %100
 store i8 0, ptr %110, align 1
 br label %127

111: ; preds = %97
 %112 = add i64 %95, %84
 %113 = icmp slt i64 %112, %83
 br i1 %113, label %118, label %114

114: ; preds = %111
 %115 = shl i64 %112, 1
 %116 = add i64 %115, 2
 %117 = call ptr @realloc(ptr %81, i64 %116)
 br label %118

118: ; preds = %111, %114
 %119 = phi i64 [ %83, %111 ], [ %116, %114 ]
 %120 = phi ptr [ %81, %111 ], [ %117, %114 ]
 %121 = getelementptr inbounds i8, ptr %120, i64 %84
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %121, ptr align 16 %7, i64 %95, i1 false)
 %122 = getelementptr inbounds i8, ptr %120, i64 %112
 store i8 0, ptr %122, align 1
 br label %127

123: ; preds = %94
 %124 = load i32, ptr %87, align 8
 %125 = call i32 @close(i32 %124)
 store i32 -1, ptr %87, align 8
 %126 = add i32 %82, -1
 br label %127

127: ; preds = %123, %118, %106, %90, %78
 %128 = phi i64 [ %86, %78 ], [ %86, %90 ], [ %100, %106 ], [ %86, %118 ], [ %86, %123 ]
 %129 = phi i64 [ %85, %78 ], [ %85, %90 ], [ %107, %106 ], [ %85, %118 ], [ %85, %123 ]
 %130 = phi i64 [ %84, %78 ], [ %84, %90 ], [ %84, %106 ], [ %112, %118 ], [ %84, %123 ]
 %131 = phi i64 [ %83, %78 ], [ %83, %90 ], [ %83, %106 ], [ %119, %118 ], [ %83, %123 ]
 %132 = phi i32 [ %82, %78 ], [ %82, %90 ], [ %82, %106 ], [ %82, %118 ], [ %126, %123 ]
 %133 = phi ptr [ %81, %78 ], [ %81, %90 ], [ %81, %106 ], [ %120, %118 ], [ %81, %123 ]
 %134 = phi ptr [ %80, %78 ], [ %80, %90 ], [ %108, %106 ], [ %80, %118 ], [ %80, %123 ]
 %135 = add i64 %79, 1
 %136 = icmp eq i64 %79, 0
 br i1 %136, label %78, label %66

137: ; preds = %68, %66
 %138 = phi i64 [ %73, %68 ], [ %130, %66 ]
 %139 = phi ptr [ %70, %68 ], [ %133, %66 ]
 %140 = phi ptr [ %69, %68 ], [ %134, %66 ]
 call void @llvm.lifetime.start.p0(i64 4, ptr %8)
 store i32 0, ptr %8, align 4
 %141 = call i32 @waitpid(i32 %22, ptr %8, i32 0)
 store ptr %140, ptr @nv_pout, align 8
 %142 = load i32, ptr %8, align 4
 %143 = and i32 %142, 127
 %144 = icmp eq i32 %143, 0
 %145 = lshr i32 %142, 8
 %146 = and i32 %145, 255
 %147 = select i1 %144, i32 %146, i32 -1
 %148 = icmp eq i32 %147, 0
 br i1 %148, label %181, label %149

149: ; preds = %137
 %150 = icmp sgt i64 %138, 0
 br i1 %150, label %151, label %158

151: ; preds = %149, %155
 %152 = phi i64 [ %156, %155 ], [ 0, %149 ]
 %153 = getelementptr inbounds i8, ptr %139, i64 %152
 %154 = load i8, ptr %153, align 1
 switch i8 %154, label %158 [
 i8 32, label %155
 i8 10, label %155
 i8 13, label %155
 i8 9, label %155
 ]

155: ; preds = %151, %151, %151, %151
 %156 = add i64 %152, 1
 %157 = icmp eq i64 %156, %138
 br i1 %157, label %158, label %151

158: ; preds = %155, %151, %149
 %159 = phi i64 [ 0, %149 ], [ %138, %155 ], [ %152, %151 ]
 %160 = icmp sgt i64 %138, %159
 br i1 %160, label %161, label %174

161: ; preds = %158, %166
 %162 = phi i64 [ %163, %166 ], [ %138, %158 ]
 %163 = add i64 %162, -1
 %164 = getelementptr inbounds i8, ptr %139, i64 %163
 %165 = load i8, ptr %164, align 1
 switch i8 %165, label %168 [
 i8 32, label %166
 i8 10, label %166
 i8 13, label %166
 i8 9, label %166
 ]

166: ; preds = %161, %161, %161, %161
 %167 = icmp sgt i64 %163, %159
 br i1 %167, label %161, label %174

168: ; preds = %161
 %169 = sub i64 %162, %159
 %170 = add i64 %169, 1
 %171 = call ptr @malloc(i64 %170)
 %172 = getelementptr inbounds i8, ptr %139, i64 %159
 call void @llvm.memcpy.p0.p0.i64(ptr align 1 %171, ptr align 1 %172, i64 %169, i1 false)
 %173 = getelementptr inbounds i8, ptr %171, i64 %169
 store i8 0, ptr %173, align 1
 br label %179

174: ; preds = %166, %158
 %175 = call i64 @strlen(ptr dereferenceable(1) %0)
 %176 = add i64 %175, 64
 %177 = call ptr @malloc(i64 %176)
 %178 = call i32 (ptr, ptr, ...) @sprintf(ptr dereferenceable(1) %177, ptr dereferenceable(1) @.nvproc.str.4, ptr %0, i32 %147)
 br label %179

179: ; preds = %174, %168
 %180 = phi ptr [ %177, %174 ], [ %171, %168 ]
 store ptr %180, ptr @nv_perr, align 8
 br label %181

181: ; preds = %137, %179
 %182 = phi i64 [ 1, %179 ], [ 0, %137 ]
 call void @llvm.lifetime.end.p0(i64 4, ptr %8)
 call void @llvm.lifetime.end.p0(i64 4096, ptr %7)
 call void @llvm.lifetime.end.p0(i64 16, ptr %6)
 br label %183

183: ; preds = %181, %24
 %184 = phi i64 [ -1, %24 ], [ %182, %181 ]
 call void @llvm.lifetime.end.p0(i64 4, ptr %5)
 br label %185

185: ; preds = %183, %17
 %186 = phi i64 [ -1, %17 ], [ %184, %183 ]
 call void @llvm.lifetime.end.p0(i64 8, ptr %4)
 call void @llvm.lifetime.end.p0(i64 8, ptr %3)
 br label %187

187: ; preds = %2, %185
 %188 = phi i64 [ %186, %185 ], [ -1, %2 ]
 ret i64 %188
}

; Function Attrs: 
define internal fastcc i32 @nv_start_check(ptr %0) {
 %2 = alloca %struct.stat, align 8
 %3 = alloca %struct.stat, align 8
 %4 = tail call ptr @strchr(ptr dereferenceable(1) %0, i32 47)
 %5 = icmp eq ptr %4, null
 br i1 %5, label %20, label %6

6: ; preds = %1
 call void @llvm.lifetime.start.p0(i64 144, ptr %2)
 %7 = call i32 @stat(ptr %0, ptr %2)
 %8 = icmp eq i32 %7, 0
 br i1 %8, label %9, label %18

9: ; preds = %6
 %10 = getelementptr inbounds %struct.stat, ptr %2, i64 0, i32 3
 %11 = load i32, ptr %10, align 8
 %12 = and i32 %11, 61440
 %13 = icmp eq i32 %12, 16384
 br i1 %13, label %18, label %14

14: ; preds = %9
 %15 = tail call i32 @access(ptr %0, i32 1)
 %16 = icmp eq i32 %15, 0
 %17 = select i1 %16, i32 0, i32 2
 br label %18

18: ; preds = %14, %9, %6
 %19 = phi i32 [ %17, %14 ], [ 1, %6 ], [ 2, %9 ]
 call void @llvm.lifetime.end.p0(i64 144, ptr %2)
 br label %74

20: ; preds = %1
 %21 = tail call ptr @getenv(ptr @.nvproc.str.7)
 %22 = icmp eq ptr %21, null
 %23 = select i1 %22, ptr @.nvproc.str.8, ptr %21
 %24 = getelementptr inbounds %struct.stat, ptr %3, i64 0, i32 3
 br label %25

25: ; preds = %62, %20
 %26 = phi i32 [ 0, %20 ], [ %63, %62 ]
 %27 = phi ptr [ %23, %20 ], [ %64, %62 ]
 %28 = phi ptr [ %23, %20 ], [ %67, %62 ]
 %29 = load i8, ptr %28, align 1
 switch i8 %29, label %62 [
 i8 58, label %30
 i8 0, label %30
 ]

30: ; preds = %25, %25
 %31 = ptrtoint ptr %28 to i64
 %32 = ptrtoint ptr %27 to i64
 %33 = sub i64 %31, %32
 %34 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %35 = add i64 %33, 3
 %36 = add i64 %35, %34
 %37 = tail call ptr @malloc(i64 %36)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %37, ptr align 1 %27, i64 %33, i1 false)
 %38 = icmp eq i64 %33, 0
 br i1 %38, label %39, label %40

39: ; preds = %30
 store i8 46, ptr %37, align 1
 br label %40

40: ; preds = %39, %30
 %41 = phi i64 [ 1, %39 ], [ %33, %30 ]
 %42 = getelementptr inbounds i8, ptr %37, i64 %41
 store i8 47, ptr %42, align 1
 %43 = getelementptr inbounds i8, ptr %42, i64 1
 %44 = tail call ptr @strcpy(ptr dereferenceable(1) %43, ptr dereferenceable(1) %0)
 call void @llvm.lifetime.start.p0(i64 144, ptr %3)
 %45 = call i32 @stat(ptr %37, ptr %3)
 %46 = icmp eq i32 %45, 0
 br i1 %46, label %47, label %55

47: ; preds = %40
 %48 = load i32, ptr %24, align 8
 %49 = and i32 %48, 61440
 %50 = icmp eq i32 %49, 16384
 br i1 %50, label %55, label %51

51: ; preds = %47
 %52 = tail call i32 @access(ptr %37, i32 1)
 %53 = icmp eq i32 %52, 0
 br i1 %53, label %54, label %55

54: ; preds = %51
 tail call void @free(ptr %37)
 br label %58

55: ; preds = %51, %47, %40
 %56 = phi i32 [ %26, %47 ], [ %26, %40 ], [ 1, %51 ]
 tail call void @free(ptr %37)
 %57 = getelementptr inbounds i8, ptr %28, i64 1
 br label %58

58: ; preds = %55, %54
 %59 = phi i1 [ true, %55 ], [ false, %54 ]
 %60 = phi i32 [ %56, %55 ], [ %26, %54 ]
 %61 = phi ptr [ %57, %55 ], [ %27, %54 ]
 call void @llvm.lifetime.end.p0(i64 144, ptr %3)
 br i1 %59, label %62, label %68

62: ; preds = %58, %25
 %63 = phi i32 [ %60, %58 ], [ %26, %25 ]
 %64 = phi ptr [ %61, %58 ], [ %27, %25 ]
 %65 = load i8, ptr %28, align 1
 %66 = icmp eq i8 %65, 0
 %67 = getelementptr inbounds i8, ptr %28, i64 1
 br i1 %66, label %68, label %25

68: ; preds = %62, %58
 %69 = phi i1 [ false, %58 ], [ true, %62 ]
 %70 = phi i32 [ %60, %58 ], [ %63, %62 ]
 %71 = icmp eq i32 %70, 0
 %72 = select i1 %71, i32 1, i32 2
 %73 = select i1 %69, i32 %72, i32 0
 br label %74

74: ; preds = %18, %68
 %75 = phi i32 [ %19, %18 ], [ %73, %68 ]
 switch i32 %75, label %80 [
 i32 1, label %77
 i32 2, label %76
 ]

76: ; preds = %74
 br label %77

77: ; preds = %74, %76
 %78 = phi ptr [ @.nvproc.str.6, %76 ], [ @.nvproc.str.5, %74 ]
 %79 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr dereferenceable(1) @nv_pwhy, i64 512, ptr %78, ptr %0)
 br label %80

80: ; preds = %77, %74
 %81 = phi i32 [ 0, %74 ], [ -1, %77 ]
 ret i32 %81
}

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: 

; Function Attrs: 

; Function Attrs: 
define internal fastcc ptr @nv_split_words(ptr %0, ptr %1, ptr %2) {
 %4 = icmp eq ptr %1, null
 br i1 %4, label %20, label %5

5: ; preds = %3
 %6 = load i8, ptr %1, align 1
 %7 = icmp eq i8 %6, 0
 br i1 %7, label %20, label %8

8: ; preds = %5, %14
 %9 = phi ptr [ %16, %14 ], [ %1, %5 ]
 %10 = phi i32 [ %15, %14 ], [ 2, %5 ]
 %11 = load i8, ptr %9, align 1
 switch i8 %11, label %14 [
 i8 0, label %17
 i8 1, label %12
 ]

12: ; preds = %8
 %13 = add i32 %10, 1
 br label %14

14: ; preds = %8, %12
 %15 = phi i32 [ %13, %12 ], [ %10, %8 ]
 %16 = getelementptr inbounds i8, ptr %9, i64 1
 br label %8

17: ; preds = %8
 %18 = sext i32 %10 to i64
 %19 = add i64 %18, 1
 br label %20

20: ; preds = %17, %5, %3
 %21 = phi i64 [ 2, %5 ], [ 2, %3 ], [ %19, %17 ]
 %22 = tail call ptr @calloc(i64 %21, i64 8)
 %23 = tail call ptr @strdup(ptr %0)
 store ptr %23, ptr %22, align 8
 br i1 %4, label %49, label %24

24: ; preds = %20
 %25 = load i8, ptr %1, align 1
 %26 = icmp eq i8 %25, 0
 br i1 %26, label %49, label %27

27: ; preds = %24, %44
 %28 = phi ptr [ %48, %44 ], [ %1, %24 ]
 %29 = phi ptr [ %45, %44 ], [ %1, %24 ]
 %30 = phi i32 [ %46, %44 ], [ 1, %24 ]
 %31 = load i8, ptr %28, align 1
 %32 = icmp ult i8 %31, 2
 br i1 %32, label %33, label %44

33: ; preds = %27
 %34 = ptrtoint ptr %28 to i64
 %35 = ptrtoint ptr %29 to i64
 %36 = sub i64 %34, %35
 %37 = add i64 %36, 1
 %38 = tail call ptr @malloc(i64 %37)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %38, ptr align 1 %29, i64 %36, i1 false)
 %39 = getelementptr inbounds i8, ptr %38, i64 %36
 store i8 0, ptr %39, align 1
 %40 = add i32 %30, 1
 %41 = sext i32 %30 to i64
 %42 = getelementptr inbounds ptr, ptr %22, i64 %41
 store ptr %38, ptr %42, align 8
 %43 = getelementptr inbounds i8, ptr %28, i64 1
 br label %44

44: ; preds = %27, %33
 %45 = phi ptr [ %43, %33 ], [ %29, %27 ]
 %46 = phi i32 [ %40, %33 ], [ %30, %27 ]
 %47 = icmp eq i8 %31, 0
 %48 = getelementptr inbounds i8, ptr %28, i64 1
 br i1 %47, label %49, label %27

49: ; preds = %44, %24, %20
 %50 = phi i32 [ 1, %24 ], [ 1, %20 ], [ %46, %44 ]
 %51 = sext i32 %50 to i64
 %52 = getelementptr inbounds ptr, ptr %22, i64 %51
 store ptr null, ptr %52, align 8
 store i32 %50, ptr %2, align 4
 ret ptr %22
}

; Function Attrs: 

; Function Attrs: 

; Function Attrs: 
declare i32 @open(ptr , i32 , ...) 

; Function Attrs: 


; Function Attrs: 

; Function Attrs: 

; Function Attrs: allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)

declare i32 @poll(ptr , i64 , i32 ) 

; Function Attrs: 

; Function Attrs: nocallback memory(argmem: readwrite)


; Function Attrs: allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: memory(argmem: read)

; Function Attrs: 
declare i32 @sprintf(ptr , ptr , ...) 

; Function Attrs: 
define i64 @nv_proc_show(ptr %0, ptr %1) {
 %3 = alloca i32, align 4
 %4 = alloca i32, align 4
 %5 = tail call fastcc i32 @nv_start_check(ptr %0)
 %6 = icmp slt i32 %5, 0
 br i1 %6, label %29, label %7

7: ; preds = %2
 call void @llvm.lifetime.start.p0(i64 4, ptr %3)
 %8 = call fastcc ptr @nv_split_words(ptr %0, ptr %1, ptr %3)
 %9 = tail call i32 @fflush(ptr null)
 %10 = tail call i32 @fork()
 %11 = icmp slt i32 %10, 0
 br i1 %11, label %12, label %14

12: ; preds = %7
 %13 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr dereferenceable(1) @nv_pwhy, i64 512, ptr @.nvproc.str.2, ptr %0)
 br label %27

14: ; preds = %7
 %15 = icmp eq i32 %10, 0
 br i1 %15, label %16, label %18

16: ; preds = %14
 %17 = tail call i32 @execvp(ptr %0, ptr %8)
 tail call void @_exit(i32 127)
 unreachable

18: ; preds = %14
 call void @llvm.lifetime.start.p0(i64 4, ptr %4)
 store i32 0, ptr %4, align 4
 %19 = call i32 @waitpid(i32 %10, ptr %4, i32 0)
 %20 = load i32, ptr %4, align 4
 %21 = and i32 %20, 127
 %22 = icmp eq i32 %21, 0
 %23 = lshr i32 %20, 8
 %24 = and i32 %23, 255
 %25 = select i1 %22, i32 %24, i32 -1
 %26 = sext i32 %25 to i64
 call void @llvm.lifetime.end.p0(i64 4, ptr %4)
 br label %27

27: ; preds = %18, %12
 %28 = phi i64 [ -2, %12 ], [ %26, %18 ]
 call void @llvm.lifetime.end.p0(i64 4, ptr %3)
 br label %29

29: ; preds = %2, %27
 %30 = phi i64 [ %28, %27 ], [ -2, %2 ]
 ret i64 %30
}

; Function Attrs: memory(argmem: read)

; Function Attrs: 
declare i32 @stat(ptr , ptr ) 

; Function Attrs: 

; Function Attrs: memory(read)

; Function Attrs: memory(argmem: readwrite)

; Function Attrs: allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)




; ---- nvgc (source: runtime/nvgc.c)

%struct.chunk = type { i32, i32, i32, i32, ptr, ptr, ptr, ptr }
%struct.large = type { ptr, i64, i64 }

@inited = internal global i1 false, align 4
@stack_base = internal global ptr null, align 8
@off = internal global i1 false, align 4
@mt = internal global i1 false, align 4
@bytes_since = internal global i64 0, align 8
@threshold = internal global i64 0, align 8
@lcount = internal global i64 0, align 8
@larr = internal global ptr null, align 8
@freelist = internal global [34 x ptr] zeroinitializer, align 16
@csizes = internal constant [34 x i32] [i32 16, i32 32, i32 48, i32 64, i32 80, i32 96, i32 112, i32 128, i32 160, i32 192, i32 224, i32 256, i32 320, i32 384, i32 448, i32 512, i32 640, i32 768, i32 896, i32 1024, i32 1280, i32 1536, i32 1792, i32 2048, i32 2560, i32 3072, i32 4096, i32 5120, i32 6144, i32 8192, i32 10240, i32 12288, i32 16384, i32 32768], align 16
@cls_for = internal global [2050 x i8] zeroinitializer, align 16
@ctab_cap = internal global i64 0, align 8
@ctab = internal global ptr null, align 8
@.nvgc.str = private constant [11 x i8] c"NIV_GC_OFF\00", align 1
@.nvgc.str.1 = private constant [13 x i8] c"NIV_GC_DEBUG\00", align 1
@debug = internal global i32 0, align 4
@.nvgc.str.2 = private constant [14 x i8] c"NIV_GC_STRESS\00", align 1
@min_thresh = internal global i64 67108864, align 8
@lockflag = internal global i32 0, align 4
@collecting = internal global i1 false, align 4
@chunks = internal global ptr null, align 8
@.nvgc.str.3 = private constant [16 x i8] c"[gc] new bytes \00", align 1
@.nvgc.str.4 = private constant [14 x i8] c", live bytes \00", align 1
@.nvgc.str.5 = private constant [2 x i8] c"\0A\00", align 1
@regbuf = internal global [256 x i64] zeroinitializer, align 16
@lo_addr = internal global i64 -1, align 8
@hi_addr = internal global i64 0, align 8
@mn = internal global i64 0, align 8
@mcap = internal global i64 0, align 8
@mstack = internal global ptr null, align 8
@.nvgc.str.6 = private constant [54 x i8] c"The program stopped: the computer has no memory left\0A\00", align 1
@cur = internal global [34 x ptr] zeroinitializer, align 16
@ctab_n = internal global i64 0, align 8
@lcap = internal global i64 0, align 8

; Function Attrs: 
define void @nv_gc_init(ptr %0) {
 %2 = load i1, ptr @inited, align 4
 br i1 %2, label %4, label %3

3: ; preds = %1
 tail call fastcc void @init_all()
 br label %4

4: ; preds = %3, %1
 store ptr %0, ptr @stack_base, align 8
 ret void
}

; Function Attrs: memory(readwrite, argmem: read)
define internal fastcc void @init_all() {
 br label %1

1: ; preds = %0, %19
 %2 = phi i64 [ 0, %0 ], [ %23, %19 ]
 %3 = phi i32 [ 0, %0 ], [ %20, %19 ]
 %4 = icmp ult i32 %3, 33
 br i1 %4, label %5, label %19

5: ; preds = %1
 %6 = zext nneg i32 %3 to i64
 %7 = trunc i64 %2 to i32
 %8 = shl i32 %7, 4
 br label %9

9: ; preds = %5, %14
 %10 = phi i64 [ %6, %5 ], [ %15, %14 ]
 %11 = getelementptr inbounds [34 x i32], ptr @csizes, i64 0, i64 %10
 %12 = load i32, ptr %11, align 4
 %13 = icmp ugt i32 %8, %12
 br i1 %13, label %14, label %17

14: ; preds = %9
 %15 = add i64 %10, 1
 %16 = icmp eq i64 %15, 33
 br i1 %16, label %19, label %9

17: ; preds = %9
 %18 = trunc i64 %10 to i32
 br label %19

19: ; preds = %17, %14, %1
 %20 = phi i32 [ %3, %1 ], [ %18, %17 ], [ 33, %14 ]
 %21 = trunc i32 %20 to i8
 %22 = getelementptr inbounds [2050 x i8], ptr @cls_for, i64 0, i64 %2
 store i8 %21, ptr %22, align 1
 %23 = add i64 %2, 1
 %24 = icmp eq i64 %23, 2049
 br i1 %24, label %25, label %1

25: ; preds = %19
 store i64 1024, ptr @ctab_cap, align 8
 %26 = tail call dereferenceable_or_null(8192) ptr @calloc(i64 1024, i64 8)
 store ptr %26, ptr @ctab, align 8
 %27 = tail call ptr @getenv(ptr @.nvgc.str)
 %28 = icmp eq ptr %27, null
 br i1 %28, label %30, label %29

29: ; preds = %25
 store i1 true, ptr @off, align 4
 br label %30

30: ; preds = %29, %25
 %31 = tail call ptr @getenv(ptr @.nvgc.str.1)
 %32 = icmp ne ptr %31, null
 %33 = zext i1 %32 to i32
 store i32 %33, ptr @debug, align 4
 %34 = tail call ptr @getenv(ptr @.nvgc.str.2)
 %35 = icmp eq ptr %34, null
 br i1 %35, label %52, label %36

36: ; preds = %30
 %37 = load i8, ptr %34, align 1
 %38 = add i8 %37, -48
 %39 = icmp ult i8 %38, 10
 br i1 %39, label %40, label %52

40: ; preds = %36, %40
 %41 = phi i8 [ %49, %40 ], [ %37, %36 ]
 %42 = phi i64 [ %47, %40 ], [ 0, %36 ]
 %43 = phi ptr [ %48, %40 ], [ %34, %36 ]
 %44 = mul i64 %42, 10
 %45 = add i8 %41, -48
 %46 = zext nneg i8 %45 to i64
 %47 = add i64 %44, %46
 %48 = getelementptr inbounds i8, ptr %43, i64 1
 %49 = load i8, ptr %48, align 1
 %50 = add i8 %49, -48
 %51 = icmp ult i8 %50, 10
 br i1 %51, label %40, label %52

52: ; preds = %40, %30, %36
 %53 = phi i64 [ 0, %36 ], [ 0, %30 ], [ %47, %40 ]
 %54 = icmp eq i64 %53, 0
 br i1 %54, label %56, label %55

55: ; preds = %52
 store i64 %53, ptr @min_thresh, align 8
 br label %56

56: ; preds = %55, %52
 %57 = load i64, ptr @min_thresh, align 8
 store i64 %57, ptr @threshold, align 8
 store i1 true, ptr @inited, align 4
 ret void
}

; Function Attrs: 
define void @nv_gc_disable() {
 %1 = load i1, ptr @inited, align 4
 br i1 %1, label %3, label %2

2: ; preds = %0
 tail call fastcc void @init_all()
 br label %3

3: ; preds = %2, %0
 store i1 true, ptr @off, align 4
 store i1 true, ptr @mt, align 4
 ret void
}

; Function Attrs: 
define ptr @nv_gc_malloc(i64 %0) {
 %2 = alloca ptr, align 8
 %3 = alloca [24 x i8], align 16
 %4 = alloca [24 x i8], align 16
 %5 = add i64 %0, 1
 %6 = load i1, ptr @inited, align 4
 br i1 %6, label %8, label %7

7: ; preds = %1
 tail call fastcc void @init_all()
 br label %8

8: ; preds = %7, %1
 %9 = load i1, ptr @mt, align 4
 br i1 %9, label %10, label %13

10: ; preds = %8, %10
 %11 = atomicrmw xchg ptr @lockflag, i32 1 seq_cst, align 4
 %12 = icmp eq i32 %11, 0
 br i1 %12, label %13, label %10

13: ; preds = %10, %8
 %14 = load i1, ptr @off, align 4
 %15 = load ptr, ptr @stack_base, align 8
 %16 = icmp eq ptr %15, null
 %17 = select i1 %14, i1 true, i1 %16
 br i1 %17, label %188, label %18

18: ; preds = %13
 %19 = load i64, ptr @bytes_since, align 8
 %20 = load i64, ptr @threshold, align 8
 %21 = icmp ult i64 %19, %20
 %22 = load i1, ptr @collecting, align 4
 %23 = or i1 %14, %22
 %24 = select i1 %21, i1 true, i1 %23
 br i1 %24, label %188, label %25

25: ; preds = %18
 store i1 true, ptr @collecting, align 4
 %26 = load ptr, ptr @larr, align 8
 %27 = load i64, ptr @lcount, align 8
 tail call void @qsort(ptr %26, i64 %27, i64 24, ptr @large_cmp)
 tail call fastcc void @mark_roots()
 tail call void @llvm.memset.p0.i64(ptr align 16 dereferenceable(272) @freelist, i8 0, i64 272, i1 false)
 %28 = load ptr, ptr @chunks, align 8
 %29 = icmp eq ptr %28, null
 br i1 %29, label %41, label %30

30: ; preds = %25, %97
 %31 = phi ptr [ %100, %97 ], [ %28, %25 ]
 %32 = phi i64 [ %98, %97 ], [ 0, %25 ]
 %33 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 2
 %34 = load i32, ptr %33, align 8
 %35 = icmp eq i32 %34, 0
 br i1 %35, label %97, label %36

36: ; preds = %30
 %37 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 4
 %38 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 5
 %39 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 6
 %40 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 3
 br label %47

41: ; preds = %97, %25
 %42 = phi i64 [ 0, %25 ], [ %98, %97 ]
 %43 = load i64, ptr @lcount, align 8
 %44 = icmp eq i64 %43, 0
 br i1 %44, label %124, label %45

45: ; preds = %41
 %46 = load ptr, ptr @larr, align 8
 br label %102

47: ; preds = %91, %36
 %48 = phi i64 [ 0, %36 ], [ %93, %91 ]
 %49 = phi i64 [ %32, %36 ], [ %92, %91 ]
 %50 = load ptr, ptr %37, align 8
 %51 = load i32, ptr %31, align 8
 %52 = zext i32 %51 to i64
 %53 = mul i64 %48, %52
 %54 = getelementptr inbounds i8, ptr %50, i64 %53
 %55 = load ptr, ptr %38, align 8
 %56 = lshr i64 %48, 3
 %57 = and i64 %56, 536870911
 %58 = getelementptr inbounds i8, ptr %55, i64 %57
 %59 = load i8, ptr %58, align 1
 %60 = zext i8 %59 to i32
 %61 = trunc i64 %48 to i32
 %62 = and i32 %61, 7
 %63 = shl i32 1, %62
 %64 = and i32 %63, %60
 %65 = icmp eq i32 %64, 0
 br i1 %65, label %80, label %66

66: ; preds = %47
 %67 = load ptr, ptr %39, align 8
 %68 = getelementptr inbounds i8, ptr %67, i64 %57
 %69 = load i8, ptr %68, align 1
 %70 = zext i8 %69 to i32
 %71 = and i32 %63, %70
 %72 = icmp eq i32 %71, 0
 br i1 %72, label %80, label %73

73: ; preds = %66
 %74 = trunc i32 %63 to i8
 %75 = xor i8 %74, -1
 %76 = and i8 %69, %75
 store i8 %76, ptr %68, align 1
 %77 = load i32, ptr %31, align 8
 %78 = zext i32 %77 to i64
 %79 = add i64 %49, %78
 br label %91

80: ; preds = %66, %47
 %81 = trunc i32 %63 to i8
 %82 = xor i8 %81, -1
 %83 = and i8 %59, %82
 store i8 %83, ptr %58, align 1
 %84 = load i32, ptr %40, align 4
 %85 = zext i32 %84 to i64
 %86 = getelementptr inbounds [34 x ptr], ptr @freelist, i64 0, i64 %85
 %87 = load ptr, ptr %86, align 8
 store ptr %87, ptr %54, align 8
 %88 = load i32, ptr %40, align 4
 %89 = zext i32 %88 to i64
 %90 = getelementptr inbounds [34 x ptr], ptr @freelist, i64 0, i64 %89
 store ptr %54, ptr %90, align 8
 br label %91

91: ; preds = %80, %73
 %92 = phi i64 [ %79, %73 ], [ %49, %80 ]
 %93 = add i64 %48, 1
 %94 = load i32, ptr %33, align 8
 %95 = zext i32 %94 to i64
 %96 = icmp ult i64 %93, %95
 br i1 %96, label %47, label %97

97: ; preds = %91, %30
 %98 = phi i64 [ %32, %30 ], [ %92, %91 ]
 %99 = getelementptr inbounds %struct.chunk, ptr %31, i64 0, i32 7
 %100 = load ptr, ptr %99, align 8
 %101 = icmp eq ptr %100, null
 br i1 %101, label %41, label %30

102: ; preds = %119, %45
 %103 = phi i64 [ 0, %45 ], [ %121, %119 ]
 %104 = phi i64 [ 0, %45 ], [ %122, %119 ]
 %105 = phi i64 [ %42, %45 ], [ %120, %119 ]
 %106 = getelementptr inbounds %struct.large, ptr %46, i64 %104, i32 2
 %107 = load i64, ptr %106, align 8
 %108 = icmp eq i64 %107, 0
 br i1 %108, label %116, label %109

109: ; preds = %102
 store i64 0, ptr %106, align 8
 %110 = getelementptr inbounds %struct.large, ptr %46, i64 %104
 %111 = getelementptr inbounds %struct.large, ptr %46, i64 %104, i32 1
 %112 = load i64, ptr %111, align 8
 %113 = add i64 %112, %105
 %114 = add i64 %103, 1
 %115 = getelementptr inbounds %struct.large, ptr %46, i64 %103
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 8 dereferenceable(24) %115, ptr align 8 dereferenceable(24) %110, i64 24, i1 false)
 br label %119

116: ; preds = %102
 %117 = getelementptr inbounds %struct.large, ptr %46, i64 %104
 %118 = load ptr, ptr %117, align 8
 tail call void @free(ptr %118)
 br label %119

119: ; preds = %116, %109
 %120 = phi i64 [ %113, %109 ], [ %105, %116 ]
 %121 = phi i64 [ %114, %109 ], [ %103, %116 ]
 %122 = add i64 %104, 1
 %123 = icmp eq i64 %122, %43
 br i1 %123, label %124, label %102

124: ; preds = %119, %41
 %125 = phi i64 [ %42, %41 ], [ %120, %119 ]
 %126 = phi i64 [ 0, %41 ], [ %121, %119 ]
 store i64 %126, ptr @lcount, align 8
 store i64 0, ptr @bytes_since, align 8
 %127 = load i64, ptr @min_thresh, align 8
 %128 = tail call i64 @llvm.umax.i64(i64 %125, i64 %127)
 store i64 %128, ptr @threshold, align 8
 %129 = load i32, ptr @debug, align 4
 %130 = icmp eq i32 %129, 0
 br i1 %130, label %187, label %131

131: ; preds = %124
 %132 = tail call i64 @write(i32 2, ptr @.nvgc.str.3, i64 15)
 call void @llvm.lifetime.start.p0(i64 24, ptr %4)
 %133 = getelementptr inbounds [24 x i8], ptr %4, i64 0, i64 23
 store i8 0, ptr %133, align 1
 %134 = icmp eq i64 %19, 0
 br i1 %134, label %135, label %137

135: ; preds = %131
 %136 = getelementptr inbounds [24 x i8], ptr %4, i64 0, i64 22
 store i8 48, ptr %136, align 2
 br label %137

137: ; preds = %135, %131
 %138 = phi i32 [ 22, %135 ], [ 23, %131 ]
 br i1 %134, label %153, label %139

139: ; preds = %137
 %140 = zext nneg i32 %138 to i64
 br label %141

141: ; preds = %141, %139
 %142 = phi i64 [ %140, %139 ], [ %147, %141 ]
 %143 = phi i64 [ %19, %139 ], [ %149, %141 ]
 %144 = urem i64 %143, 10
 %145 = trunc i64 %144 to i8
 %146 = or disjoint i8 %145, 48
 %147 = add i64 %142, -1
 %148 = getelementptr inbounds [24 x i8], ptr %4, i64 0, i64 %147
 store i8 %146, ptr %148, align 1
 %149 = udiv i64 %143, 10
 %150 = icmp ult i64 %143, 10
 br i1 %150, label %151, label %141

151: ; preds = %141
 %152 = trunc i64 %147 to i32
 br label %153

153: ; preds = %151, %137
 %154 = phi i32 [ %138, %137 ], [ %152, %151 ]
 %155 = sext i32 %154 to i64
 %156 = getelementptr inbounds i8, ptr %4, i64 %155
 %157 = call i64 @strlen(ptr dereferenceable(1) %156)
 %158 = call i64 @write(i32 2, ptr %156, i64 %157)
 call void @llvm.lifetime.end.p0(i64 24, ptr %4)
 %159 = tail call i64 @write(i32 2, ptr @.nvgc.str.4, i64 13)
 call void @llvm.lifetime.start.p0(i64 24, ptr %3)
 %160 = getelementptr inbounds [24 x i8], ptr %3, i64 0, i64 23
 store i8 0, ptr %160, align 1
 %161 = icmp eq i64 %125, 0
 br i1 %161, label %162, label %164

162: ; preds = %153
 %163 = getelementptr inbounds [24 x i8], ptr %3, i64 0, i64 22
 store i8 48, ptr %163, align 2
 br label %164

164: ; preds = %162, %153
 %165 = phi i32 [ 22, %162 ], [ 23, %153 ]
 br i1 %161, label %180, label %166

166: ; preds = %164
 %167 = zext nneg i32 %165 to i64
 br label %168

168: ; preds = %168, %166
 %169 = phi i64 [ %167, %166 ], [ %174, %168 ]
 %170 = phi i64 [ %125, %166 ], [ %176, %168 ]
 %171 = urem i64 %170, 10
 %172 = trunc i64 %171 to i8
 %173 = or disjoint i8 %172, 48
 %174 = add i64 %169, -1
 %175 = getelementptr inbounds [24 x i8], ptr %3, i64 0, i64 %174
 store i8 %173, ptr %175, align 1
 %176 = udiv i64 %170, 10
 %177 = icmp ult i64 %170, 10
 br i1 %177, label %178, label %168

178: ; preds = %168
 %179 = trunc i64 %174 to i32
 br label %180

180: ; preds = %178, %164
 %181 = phi i32 [ %165, %164 ], [ %179, %178 ]
 %182 = sext i32 %181 to i64
 %183 = getelementptr inbounds i8, ptr %3, i64 %182
 %184 = call i64 @strlen(ptr dereferenceable(1) %183)
 %185 = call i64 @write(i32 2, ptr %183, i64 %184)
 call void @llvm.lifetime.end.p0(i64 24, ptr %3)
 %186 = tail call i64 @write(i32 2, ptr @.nvgc.str.5, i64 1)
 br label %187

187: ; preds = %180, %124
 store i1 false, ptr @collecting, align 4
 br label %188

188: ; preds = %187, %18, %13
 %189 = load i64, ptr @bytes_since, align 8
 %190 = add i64 %189, %5
 store i64 %190, ptr @bytes_since, align 8
 %191 = icmp ult i64 %5, 32769
 br i1 %191, label %192, label %356

192: ; preds = %188
 %193 = add i64 %0, 16
 %194 = lshr i64 %193, 4
 %195 = getelementptr inbounds [2050 x i8], ptr @cls_for, i64 0, i64 %194
 %196 = load i8, ptr %195, align 1
 %197 = zext i8 %196 to i32
 %198 = zext i8 %196 to i64
 %199 = getelementptr inbounds [34 x ptr], ptr @freelist, i64 0, i64 %198
 %200 = load ptr, ptr %199, align 8
 %201 = icmp eq ptr %200, null
 br i1 %201, label %232, label %202

202: ; preds = %192
 %203 = load ptr, ptr %200, align 8
 store ptr %203, ptr %199, align 8
 %204 = ptrtoint ptr %200 to i64
 %205 = and i64 %204, -1048576
 %206 = lshr i64 %204, 20
 %207 = load i64, ptr @ctab_cap, align 8
 %208 = add i64 %207, -1
 %209 = load ptr, ptr @ctab, align 8
 %210 = and i64 %208, %206
 %211 = getelementptr inbounds i64, ptr %209, i64 %210
 %212 = load i64, ptr %211, align 8
 %213 = icmp ne i64 %212, 0
 tail call void @llvm.assume(i1 %213)
 %214 = icmp eq i64 %212, %205
 br i1 %214, label %223, label %215

215: ; preds = %202, %215
 %216 = phi i64 [ %218, %215 ], [ %210, %202 ]
 %217 = add i64 %216, 1
 %218 = and i64 %217, %208
 %219 = getelementptr inbounds i64, ptr %209, i64 %218
 %220 = load i64, ptr %219, align 8
 %221 = icmp ne i64 %220, 0
 tail call void @llvm.assume(i1 %221)
 %222 = icmp eq i64 %220, %205
 br i1 %222, label %223, label %215

223: ; preds = %215, %202
 %224 = inttoptr i64 %205 to ptr
 %225 = getelementptr inbounds %struct.chunk, ptr %224, i64 0, i32 4
 %226 = load ptr, ptr %225, align 16
 %227 = ptrtoint ptr %226 to i64
 %228 = sub i64 %204, %227
 %229 = load i32, ptr %224, align 1048576
 %230 = zext i32 %229 to i64
 %231 = udiv i64 %228, %230
 br label %341

232: ; preds = %192
 %233 = getelementptr inbounds [34 x ptr], ptr @cur, i64 0, i64 %198
 %234 = load ptr, ptr %233, align 8
 %235 = icmp eq ptr %234, null
 br i1 %235, label %242, label %236

236: ; preds = %232
 %237 = getelementptr inbounds %struct.chunk, ptr %234, i64 0, i32 2
 %238 = load i32, ptr %237, align 8
 %239 = getelementptr inbounds %struct.chunk, ptr %234, i64 0, i32 1
 %240 = load i32, ptr %239, align 4
 %241 = icmp eq i32 %238, %240
 br i1 %241, label %242, label %329

242: ; preds = %236, %232
 call void @llvm.lifetime.start.p0(i64 8, ptr %2)
 store ptr null, ptr %2, align 8
 %243 = call i32 @posix_memalign(ptr %2, i64 1048576, i64 1048576)
 %244 = icmp eq i32 %243, 0
 %245 = load ptr, ptr %2, align 8
 %246 = icmp ne ptr %245, null
 %247 = select i1 %244, i1 %246, i1 false
 br i1 %247, label %249, label %248

248: ; preds = %242
 call fastcc void @say(ptr @.nvgc.str.6)
 call void @_exit(i32 101)
 unreachable

249: ; preds = %242
 %250 = getelementptr inbounds [34 x i32], ptr @csizes, i64 0, i64 %198
 %251 = load i32, ptr %250, align 4
 store i32 %251, ptr %245, align 8
 %252 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 3
 store i32 %197, ptr %252, align 4
 %253 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 2
 store i32 0, ptr %253, align 8
 %254 = load ptr, ptr %2, align 8
 %255 = getelementptr inbounds i8, ptr %254, i64 16432
 %256 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 4
 store ptr %255, ptr %256, align 8
 %257 = udiv i32 1032144, %251
 %258 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 1
 store i32 %257, ptr %258, align 4
 %259 = load ptr, ptr %2, align 8
 %260 = getelementptr inbounds i8, ptr %259, i64 48
 %261 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 5
 store ptr %260, ptr %261, align 8
 %262 = getelementptr inbounds i8, ptr %259, i64 8240
 %263 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 6
 store ptr %262, ptr %263, align 8
 call void @llvm.memset.p0.i64(ptr align 1 dereferenceable(16384) %260, i8 0, i64 16384, i1 false)
 %264 = load ptr, ptr @chunks, align 8
 %265 = getelementptr inbounds %struct.chunk, ptr %245, i64 0, i32 7
 store ptr %264, ptr %265, align 8
 store ptr %245, ptr @chunks, align 8
 %266 = load i64, ptr @ctab_n, align 8
 %267 = shl i64 %266, 1
 %268 = load i64, ptr @ctab_cap, align 8
 %269 = icmp ult i64 %267, %268
 br i1 %269, label %300, label %270

270: ; preds = %249
 %271 = load ptr, ptr @ctab, align 8
 %272 = shl i64 %268, 1
 store i64 %272, ptr @ctab_cap, align 8
 %273 = call ptr @calloc(i64 %272, i64 8)
 store ptr %273, ptr @ctab, align 8
 store i64 0, ptr @ctab_n, align 8
 %274 = icmp eq i64 %268, 0
 br i1 %274, label %299, label %275

275: ; preds = %270
 %276 = add i64 %272, -1
 br label %277

277: ; preds = %295, %275
 %278 = phi i64 [ 0, %275 ], [ %297, %295 ]
 %279 = phi i64 [ 0, %275 ], [ %296, %295 ]
 %280 = getelementptr inbounds i64, ptr %271, i64 %278
 %281 = load i64, ptr %280, align 8
 %282 = icmp eq i64 %281, 0
 br i1 %282, label %295, label %283

283: ; preds = %277
 %284 = lshr i64 %281, 20
 br label %285

285: ; preds = %285, %283
 %286 = phi i64 [ %284, %283 ], [ %291, %285 ]
 %287 = and i64 %286, %276
 %288 = getelementptr inbounds i64, ptr %273, i64 %287
 %289 = load i64, ptr %288, align 8
 %290 = icmp eq i64 %289, 0
 %291 = add i64 %287, 1
 br i1 %290, label %292, label %285

292: ; preds = %285
 %293 = getelementptr inbounds i64, ptr %273, i64 %287
 store i64 %281, ptr %293, align 8
 %294 = add i64 %279, 1
 store i64 %294, ptr @ctab_n, align 8
 br label %295

295: ; preds = %292, %277
 %296 = phi i64 [ %279, %277 ], [ %294, %292 ]
 %297 = add i64 %278, 1
 %298 = icmp eq i64 %297, %268
 br i1 %298, label %299, label %277

299: ; preds = %295, %270
 call void @free(ptr %271)
 br label %300

300: ; preds = %299, %249
 %301 = load ptr, ptr %2, align 8
 %302 = ptrtoint ptr %301 to i64
 %303 = lshr i64 %302, 20
 %304 = load i64, ptr @ctab_cap, align 8
 %305 = add i64 %304, -1
 %306 = load ptr, ptr @ctab, align 8
 br label %307

307: ; preds = %307, %300
 %308 = phi i64 [ %303, %300 ], [ %313, %307 ]
 %309 = and i64 %308, %305
 %310 = getelementptr inbounds i64, ptr %306, i64 %309
 %311 = load i64, ptr %310, align 8
 %312 = icmp eq i64 %311, 0
 %313 = add i64 %309, 1
 br i1 %312, label %314, label %307

314: ; preds = %307
 %315 = getelementptr inbounds i64, ptr %306, i64 %309
 store i64 %302, ptr %315, align 8
 %316 = load i64, ptr @ctab_n, align 8
 %317 = add i64 %316, 1
 store i64 %317, ptr @ctab_n, align 8
 %318 = load ptr, ptr %2, align 8
 %319 = ptrtoint ptr %318 to i64
 %320 = load i64, ptr @lo_addr, align 8
 %321 = icmp ugt i64 %320, %319
 br i1 %321, label %322, label %323

322: ; preds = %314
 store i64 %319, ptr @lo_addr, align 8
 br label %323

323: ; preds = %322, %314
 %324 = add i64 %319, 1048576
 %325 = load i64, ptr @hi_addr, align 8
 %326 = icmp ugt i64 %324, %325
 br i1 %326, label %327, label %328

327: ; preds = %323
 store i64 %324, ptr @hi_addr, align 8
 br label %328

328: ; preds = %327, %323
 call void @llvm.lifetime.end.p0(i64 8, ptr %2)
 store ptr %245, ptr %233, align 8
 br label %329

329: ; preds = %328, %236
 %330 = phi ptr [ %245, %328 ], [ %234, %236 ]
 %331 = getelementptr inbounds %struct.chunk, ptr %330, i64 0, i32 2
 %332 = load i32, ptr %331, align 8
 %333 = add i32 %332, 1
 store i32 %333, ptr %331, align 8
 %334 = zext i32 %332 to i64
 %335 = getelementptr inbounds %struct.chunk, ptr %330, i64 0, i32 4
 %336 = load ptr, ptr %335, align 8
 %337 = load i32, ptr %330, align 8
 %338 = zext i32 %337 to i64
 %339 = mul i64 %338, %334
 %340 = getelementptr inbounds i8, ptr %336, i64 %339
 br label %341

341: ; preds = %223, %329
 %342 = phi ptr [ %200, %223 ], [ %340, %329 ]
 %343 = phi ptr [ %224, %223 ], [ %330, %329 ]
 %344 = phi i64 [ %231, %223 ], [ %334, %329 ]
 %345 = trunc i64 %344 to i8
 %346 = and i8 %345, 7
 %347 = shl i8 1, %346
 %348 = getelementptr inbounds %struct.chunk, ptr %343, i64 0, i32 5
 %349 = load ptr, ptr %348, align 8
 %350 = lshr i64 %344, 3
 %351 = getelementptr inbounds i8, ptr %349, i64 %350
 %352 = load i8, ptr %351, align 1
 %353 = or i8 %347, %352
 store i8 %353, ptr %351, align 1
 %354 = load i32, ptr %343, align 8
 %355 = zext i32 %354 to i64
 call void @llvm.memset.p0.i64(ptr align 1 %342, i8 0, i64 %355, i1 false)
 br label %386

356: ; preds = %188
 %357 = tail call ptr @calloc(i64 1, i64 %5)
 %358 = icmp eq ptr %357, null
 br i1 %358, label %359, label %360

359: ; preds = %356
 tail call fastcc void @say(ptr @.nvgc.str.6)
 tail call void @_exit(i32 101)
 unreachable

360: ; preds = %356
 %361 = load i64, ptr @lcount, align 8
 %362 = load i64, ptr @lcap, align 8
 %363 = icmp eq i64 %361, %362
 br i1 %363, label %364, label %371

364: ; preds = %360
 %365 = icmp eq i64 %362, 0
 %366 = shl i64 %362, 1
 %367 = select i1 %365, i64 256, i64 %366
 store i64 %367, ptr @lcap, align 8
 %368 = load ptr, ptr @larr, align 8
 %369 = mul i64 %367, 24
 %370 = tail call ptr @realloc(ptr %368, i64 %369)
 store ptr %370, ptr @larr, align 8
 br label %371

371: ; preds = %364, %360
 %372 = load ptr, ptr @larr, align 8
 %373 = getelementptr inbounds %struct.large, ptr %372, i64 %361
 store ptr %357, ptr %373, align 8
 %374 = getelementptr inbounds %struct.large, ptr %372, i64 %361, i32 1
 store i64 %5, ptr %374, align 8
 %375 = getelementptr inbounds %struct.large, ptr %372, i64 %361, i32 2
 store i64 0, ptr %375, align 8
 %376 = add i64 %361, 1
 store i64 %376, ptr @lcount, align 8
 %377 = ptrtoint ptr %357 to i64
 %378 = load i64, ptr @lo_addr, align 8
 %379 = icmp ugt i64 %378, %377
 br i1 %379, label %380, label %381

380: ; preds = %371
 store i64 %377, ptr @lo_addr, align 8
 br label %381

381: ; preds = %380, %371
 %382 = add i64 %5, %377
 %383 = load i64, ptr @hi_addr, align 8
 %384 = icmp ugt i64 %382, %383
 br i1 %384, label %385, label %386

385: ; preds = %381
 store i64 %382, ptr @hi_addr, align 8
 br label %386

386: ; preds = %385, %381, %341
 %387 = phi ptr [ %342, %341 ], [ %357, %381 ], [ %357, %385 ]
 %388 = load i1, ptr @mt, align 4
 br i1 %388, label %389, label %390

389: ; preds = %386
 store atomic i32 0, ptr @lockflag release, align 4
 br label %390

390: ; preds = %389, %386
 ret ptr %387
}

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: 
define ptr @nv_gc_calloc(i64 %0, i64 %1) {
 %3 = mul i64 %1, %0
 %4 = tail call ptr @nv_gc_malloc(i64 %3)
 ret ptr %4
}

; Function Attrs: 
define ptr @nv_gc_realloc(ptr %0, i64 %1) {
 %3 = icmp eq ptr %0, null
 br i1 %3, label %4, label %6

4: ; preds = %2
 %5 = tail call ptr @nv_gc_malloc(i64 %1)
 br label %97

6: ; preds = %2
 %7 = load i1, ptr @mt, align 4
 br i1 %7, label %8, label %11

8: ; preds = %6, %8
 %9 = atomicrmw xchg ptr @lockflag, i32 1 seq_cst, align 4
 %10 = icmp eq i32 %9, 0
 br i1 %10, label %11, label %8

11: ; preds = %8, %6
 %12 = ptrtoint ptr %0 to i64
 %13 = and i64 %12, -1048576
 %14 = lshr i64 %12, 20
 %15 = load i64, ptr @ctab_cap, align 8
 %16 = add i64 %15, -1
 %17 = load ptr, ptr @ctab, align 8
 %18 = and i64 %16, %14
 %19 = getelementptr inbounds i64, ptr %17, i64 %18
 %20 = load i64, ptr %19, align 8
 %21 = icmp eq i64 %20, 0
 br i1 %21, label %34, label %28

22: ; preds = %28
 %23 = add i64 %30, 1
 %24 = and i64 %23, %16
 %25 = getelementptr inbounds i64, ptr %17, i64 %24
 %26 = load i64, ptr %25, align 8
 %27 = icmp eq i64 %26, 0
 br i1 %27, label %34, label %28

28: ; preds = %11, %22
 %29 = phi i64 [ %26, %22 ], [ %20, %11 ]
 %30 = phi i64 [ %24, %22 ], [ %18, %11 ]
 %31 = icmp eq i64 %29, %13
 br i1 %31, label %32, label %22

32: ; preds = %28
 %33 = inttoptr i64 %13 to ptr
 br label %34

34: ; preds = %22, %32, %11
 %35 = phi ptr [ %33, %32 ], [ null, %11 ], [ null, %22 ]
 %36 = icmp eq ptr %35, null
 br i1 %36, label %68, label %37

37: ; preds = %34
 %38 = getelementptr inbounds %struct.chunk, ptr %35, i64 0, i32 4
 %39 = load ptr, ptr %38, align 8
 %40 = icmp ugt ptr %39, %0
 br i1 %40, label %82, label %41

41: ; preds = %37
 %42 = ptrtoint ptr %39 to i64
 %43 = sub i64 %12, %42
 %44 = load i32, ptr %35, align 8
 %45 = zext i32 %44 to i64
 %46 = udiv i64 %43, %45
 %47 = getelementptr inbounds %struct.chunk, ptr %35, i64 0, i32 2
 %48 = load i32, ptr %47, align 8
 %49 = zext i32 %48 to i64
 %50 = icmp ult i64 %46, %49
 br i1 %50, label %51, label %82

51: ; preds = %41
 %52 = getelementptr inbounds %struct.chunk, ptr %35, i64 0, i32 5
 %53 = load ptr, ptr %52, align 8
 %54 = lshr i64 %46, 3
 %55 = getelementptr inbounds i8, ptr %53, i64 %54
 %56 = load i8, ptr %55, align 1
 %57 = zext i8 %56 to i32
 %58 = trunc i64 %46 to i32
 %59 = and i32 %58, 7
 %60 = shl i32 1, %59
 %61 = and i32 %60, %57
 %62 = icmp ne i32 %61, 0
 %63 = mul i64 %46, %45
 %64 = getelementptr inbounds i8, ptr %39, i64 %63
 %65 = icmp eq ptr %64, %0
 %66 = select i1 %62, i1 %65, i1 false
 %67 = select i1 %66, i64 %45, i64 0
 br label %82

68: ; preds = %34
 %69 = load i64, ptr @lcount, align 8
 %70 = load ptr, ptr @larr, align 8
 br label %71

71: ; preds = %74, %68
 %72 = phi i64 [ %69, %68 ], [ %75, %74 ]
 %73 = icmp eq i64 %72, 0
 br i1 %73, label %82, label %74

74: ; preds = %71
 %75 = add i64 %72, -1
 %76 = getelementptr inbounds %struct.large, ptr %70, i64 %75
 %77 = load ptr, ptr %76, align 8
 %78 = icmp eq ptr %77, %0
 br i1 %78, label %79, label %71

79: ; preds = %74
 %80 = getelementptr inbounds %struct.large, ptr %70, i64 %75, i32 1
 %81 = load i64, ptr %80, align 8
 br label %82

82: ; preds = %71, %37, %41, %51, %79
 %83 = phi i64 [ 0, %37 ], [ 0, %41 ], [ %81, %79 ], [ %67, %51 ], [ 0, %71 ]
 %84 = load i1, ptr @mt, align 4
 br i1 %84, label %85, label %86

85: ; preds = %82
 store atomic i32 0, ptr @lockflag release, align 4
 br label %86

86: ; preds = %85, %82
 %87 = icmp eq i64 %83, 0
 br i1 %87, label %88, label %90

88: ; preds = %86
 %89 = tail call ptr @realloc(ptr %0, i64 %1)
 br label %97

90: ; preds = %86
 %91 = add i64 %1, 1
 %92 = icmp ugt i64 %91, %83
 br i1 %92, label %93, label %97

93: ; preds = %90
 %94 = tail call ptr @nv_gc_malloc(i64 %1)
 %95 = add i64 %83, -1
 %96 = tail call i64 @llvm.umin.i64(i64 %95, i64 %1)
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %94, ptr align 1 %0, i64 %96, i1 false)
 br label %97

97: ; preds = %90, %93, %88, %4
 %98 = phi ptr [ %89, %88 ], [ %94, %93 ], [ %5, %4 ], [ %0, %90 ]
 ret ptr %98
}

; Function Attrs: allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: nocallback memory(argmem: readwrite)

; Function Attrs: 
define void @nv_gc_free(ptr %0) {
 %2 = icmp eq ptr %0, null
 br i1 %2, label %142, label %3

3: ; preds = %1
 %4 = load i1, ptr @mt, align 4
 br i1 %4, label %5, label %8

5: ; preds = %3, %5
 %6 = atomicrmw xchg ptr @lockflag, i32 1 seq_cst, align 4
 %7 = icmp eq i32 %6, 0
 br i1 %7, label %8, label %5

8: ; preds = %5, %3
 %9 = ptrtoint ptr %0 to i64
 %10 = and i64 %9, -1048576
 %11 = lshr i64 %9, 20
 %12 = load i64, ptr @ctab_cap, align 8
 %13 = add i64 %12, -1
 %14 = load ptr, ptr @ctab, align 8
 %15 = and i64 %13, %11
 %16 = getelementptr inbounds i64, ptr %14, i64 %15
 %17 = load i64, ptr %16, align 8
 %18 = icmp ne i64 %17, 0
 br i1 %18, label %25, label %31

19: ; preds = %25
 %20 = add i64 %27, 1
 %21 = and i64 %20, %13
 %22 = getelementptr inbounds i64, ptr %14, i64 %21
 %23 = load i64, ptr %22, align 8
 %24 = icmp eq i64 %23, 0
 br i1 %24, label %31, label %25

25: ; preds = %8, %19
 %26 = phi i64 [ %23, %19 ], [ %17, %8 ]
 %27 = phi i64 [ %21, %19 ], [ %15, %8 ]
 %28 = icmp eq i64 %26, %10
 br i1 %28, label %29, label %19

29: ; preds = %25
 %30 = inttoptr i64 %10 to ptr
 br label %31

31: ; preds = %19, %29, %8
 %32 = phi ptr [ %30, %29 ], [ null, %8 ], [ null, %19 ]
 %33 = icmp eq ptr %32, null
 br i1 %33, label %65, label %34

34: ; preds = %31
 %35 = getelementptr inbounds %struct.chunk, ptr %32, i64 0, i32 4
 %36 = load ptr, ptr %35, align 8
 %37 = icmp ugt ptr %36, %0
 br i1 %37, label %79, label %38

38: ; preds = %34
 %39 = ptrtoint ptr %36 to i64
 %40 = sub i64 %9, %39
 %41 = load i32, ptr %32, align 8
 %42 = zext i32 %41 to i64
 %43 = udiv i64 %40, %42
 %44 = getelementptr inbounds %struct.chunk, ptr %32, i64 0, i32 2
 %45 = load i32, ptr %44, align 8
 %46 = zext i32 %45 to i64
 %47 = icmp ult i64 %43, %46
 br i1 %47, label %48, label %79

48: ; preds = %38
 %49 = getelementptr inbounds %struct.chunk, ptr %32, i64 0, i32 5
 %50 = load ptr, ptr %49, align 8
 %51 = lshr i64 %43, 3
 %52 = getelementptr inbounds i8, ptr %50, i64 %51
 %53 = load i8, ptr %52, align 1
 %54 = zext i8 %53 to i32
 %55 = trunc i64 %43 to i32
 %56 = and i32 %55, 7
 %57 = shl i32 1, %56
 %58 = and i32 %57, %54
 %59 = icmp ne i32 %58, 0
 %60 = mul i64 %43, %42
 %61 = getelementptr inbounds i8, ptr %36, i64 %60
 %62 = icmp eq ptr %61, %0
 %63 = select i1 %59, i1 %62, i1 false
 %64 = select i1 %63, i64 %42, i64 0
 br label %79

65: ; preds = %31
 %66 = load i64, ptr @lcount, align 8
 %67 = load ptr, ptr @larr, align 8
 br label %68

68: ; preds = %71, %65
 %69 = phi i64 [ %66, %65 ], [ %72, %71 ]
 %70 = icmp eq i64 %69, 0
 br i1 %70, label %79, label %71

71: ; preds = %68
 %72 = add i64 %69, -1
 %73 = getelementptr inbounds %struct.large, ptr %67, i64 %72
 %74 = load ptr, ptr %73, align 8
 %75 = icmp eq ptr %74, %0
 br i1 %75, label %76, label %68

76: ; preds = %71
 %77 = getelementptr inbounds %struct.large, ptr %67, i64 %72, i32 1
 %78 = load i64, ptr %77, align 8
 br label %79

79: ; preds = %68, %34, %38, %48, %76
 %80 = phi i1 [ false, %76 ], [ true, %34 ], [ true, %48 ], [ true, %38 ], [ true, %68 ]
 %81 = phi i64 [ %78, %76 ], [ 0, %34 ], [ %64, %48 ], [ 0, %38 ], [ 0, %68 ]
 %82 = icmp eq i64 %81, 0
 br i1 %82, label %83, label %87

83: ; preds = %79
 %84 = load i1, ptr @mt, align 4
 br i1 %84, label %85, label %86

85: ; preds = %83
 store atomic i32 0, ptr @lockflag release, align 4
 br label %86

86: ; preds = %85, %83
 tail call void @free(ptr %0)
 br label %142

87: ; preds = %79
 br i1 %80, label %102, label %88

88: ; preds = %87
 %89 = load i64, ptr @lcount, align 8
 %90 = load ptr, ptr @larr, align 8
 br label %91

91: ; preds = %94, %88
 %92 = phi i64 [ %89, %88 ], [ %95, %94 ]
 %93 = icmp eq i64 %92, 0
 br i1 %93, label %139, label %94

94: ; preds = %91
 %95 = add i64 %92, -1
 %96 = getelementptr inbounds %struct.large, ptr %90, i64 %95
 %97 = load ptr, ptr %96, align 8
 %98 = icmp eq ptr %97, %0
 br i1 %98, label %99, label %91

99: ; preds = %94
 tail call void @free(ptr %0)
 %100 = add i64 %89, -1
 store i64 %100, ptr @lcount, align 8
 %101 = getelementptr inbounds %struct.large, ptr %90, i64 %100
 tail call void @llvm.memcpy.p0.p0.i64(ptr align 8 dereferenceable(24) %96, ptr align 8 dereferenceable(24) %101, i64 24, i1 false)
 br label %139

102: ; preds = %87
 tail call void @llvm.assume(i1 %18)
 %103 = icmp eq i64 %17, %10
 br i1 %103, label %112, label %104

104: ; preds = %102, %104
 %105 = phi i64 [ %107, %104 ], [ %15, %102 ]
 %106 = add i64 %105, 1
 %107 = and i64 %106, %13
 %108 = getelementptr inbounds i64, ptr %14, i64 %107
 %109 = load i64, ptr %108, align 8
 %110 = icmp ne i64 %109, 0
 tail call void @llvm.assume(i1 %110)
 %111 = icmp eq i64 %109, %10
 br i1 %111, label %112, label %104

112: ; preds = %104, %102
 %113 = inttoptr i64 %10 to ptr
 %114 = getelementptr inbounds %struct.chunk, ptr %113, i64 0, i32 4
 %115 = load ptr, ptr %114, align 16
 %116 = ptrtoint ptr %115 to i64
 %117 = sub i64 %9, %116
 %118 = load i32, ptr %113, align 1048576
 %119 = zext i32 %118 to i64
 %120 = udiv i64 %117, %119
 %121 = trunc i64 %120 to i8
 %122 = and i8 %121, 7
 %123 = shl i8 1, %122
 %124 = xor i8 %123, -1
 %125 = getelementptr inbounds %struct.chunk, ptr %113, i64 0, i32 5
 %126 = load ptr, ptr %125, align 8
 %127 = lshr i64 %120, 3
 %128 = getelementptr inbounds i8, ptr %126, i64 %127
 %129 = load i8, ptr %128, align 1
 %130 = and i8 %129, %124
 store i8 %130, ptr %128, align 1
 %131 = getelementptr inbounds %struct.chunk, ptr %113, i64 0, i32 3
 %132 = load i32, ptr %131, align 4
 %133 = zext i32 %132 to i64
 %134 = getelementptr inbounds [34 x ptr], ptr @freelist, i64 0, i64 %133
 %135 = load ptr, ptr %134, align 8
 store ptr %135, ptr %0, align 8
 %136 = load i32, ptr %131, align 4
 %137 = zext i32 %136 to i64
 %138 = getelementptr inbounds [34 x ptr], ptr @freelist, i64 0, i64 %137
 store ptr %0, ptr %138, align 8
 br label %139

139: ; preds = %91, %99, %112
 %140 = load i1, ptr @mt, align 4
 br i1 %140, label %141, label %142

141: ; preds = %139
 store atomic i32 0, ptr @lockflag release, align 4
 br label %142

142: ; preds = %139, %141, %1, %86
 ret void
}

; Function Attrs: allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)

; Function Attrs: memory(read)

; Function Attrs: 

; Function Attrs: memory(argmem: read)
define internal i32 @large_cmp(ptr %0, ptr %1) {
 %3 = load ptr, ptr %0, align 8
 %4 = load ptr, ptr %1, align 8
 %5 = icmp ult ptr %3, %4
 %6 = icmp ugt ptr %3, %4
 %7 = zext i1 %6 to i32
 %8 = select i1 %5, i32 -1, i32 %7
 ret i32 %8
}

; Function Attrs: noinline 
define internal fastcc void @mark_roots() {
 call void @llvm.eh.unwind.init()
 %1 = call i32 @_setjmp(ptr @regbuf)
 %2 = call ptr @llvm.frameaddress.p0(i32 0)
 %3 = ptrtoint ptr %2 to i64
 %4 = and i64 %3, -8
 %5 = add i64 %4, -1024
 %6 = load ptr, ptr @stack_base, align 8
 %7 = ptrtoint ptr %6 to i64
 %8 = icmp ult i64 %5, %7
 br i1 %8, label %9, label %10

9: ; preds = %0
 call fastcc void @scan_range(i64 %5, i64 %7)
 br label %10

10: ; preds = %9, %0
 call fastcc void @scan_range(i64 ptrtoint (ptr @regbuf to i64), i64 add (i64 ptrtoint (ptr @regbuf to i64), i64 2048))
 %11 = load i64, ptr @mn, align 8
 %12 = icmp eq i64 %11, 0
 br i1 %12, label %25, label %13

13: ; preds = %10, %13
 %14 = phi i64 [ %23, %13 ], [ %11, %10 ]
 %15 = load ptr, ptr @mstack, align 8
 %16 = add i64 %14, -1
 store i64 %16, ptr @mn, align 8
 %17 = getelementptr inbounds i64, ptr %15, i64 %16
 %18 = load i64, ptr %17, align 8
 %19 = add i64 %14, -2
 store i64 %19, ptr @mn, align 8
 %20 = getelementptr inbounds i64, ptr %15, i64 %19
 %21 = load i64, ptr %20, align 8
 %22 = add i64 %21, %18
 call fastcc void @scan_range(i64 %21, i64 %22)
 %23 = load i64, ptr @mn, align 8
 %24 = icmp eq i64 %23, 0
 br i1 %24, label %25, label %13

25: ; preds = %13, %10
 ret void
}

; Function Attrs: 
define internal fastcc void @say(ptr %0) {
 %2 = tail call i64 @strlen(ptr dereferenceable(1) %0)
 %3 = tail call i64 @write(i32 2, ptr %0, i64 %2)
 ret void
}

; Function Attrs: 
declare void @llvm.eh.unwind.init()

; Function Attrs: returns_twice
declare i32 @_setjmp(ptr ) 

; Function Attrs: nocallback memory(none)
declare ptr @llvm.frameaddress.p0(i32 )

; Function Attrs: 
define internal fastcc void @scan_range(i64 %0, i64 %1) {
 %3 = add i64 %0, 7
 %4 = and i64 %3, -8
 %5 = add i64 %4, 8
 %6 = icmp ugt i64 %5, %1
 br i1 %6, label %160, label %7

7: ; preds = %2, %157
 %8 = phi i64 [ %158, %157 ], [ %5, %2 ]
 %9 = phi i64 [ %8, %157 ], [ %4, %2 ]
 %10 = inttoptr i64 %9 to ptr
 %11 = load i64, ptr %10, align 8
 %12 = load i64, ptr @lo_addr, align 8
 %13 = icmp ule i64 %12, %11
 %14 = load i64, ptr @hi_addr, align 8
 %15 = icmp ugt i64 %14, %11
 %16 = select i1 %13, i1 %15, i1 false
 br i1 %16, label %17, label %157

17: ; preds = %7
 %18 = and i64 %11, -1048576
 %19 = lshr i64 %11, 20
 %20 = load i64, ptr @ctab_cap, align 8
 %21 = add i64 %20, -1
 %22 = load ptr, ptr @ctab, align 8
 %23 = and i64 %21, %19
 %24 = getelementptr inbounds i64, ptr %22, i64 %23
 %25 = load i64, ptr %24, align 8
 %26 = icmp eq i64 %25, 0
 br i1 %26, label %39, label %33

27: ; preds = %33
 %28 = add i64 %35, 1
 %29 = and i64 %28, %21
 %30 = getelementptr inbounds i64, ptr %22, i64 %29
 %31 = load i64, ptr %30, align 8
 %32 = icmp eq i64 %31, 0
 br i1 %32, label %39, label %33

33: ; preds = %17, %27
 %34 = phi i64 [ %31, %27 ], [ %25, %17 ]
 %35 = phi i64 [ %29, %27 ], [ %23, %17 ]
 %36 = icmp eq i64 %34, %18
 br i1 %36, label %37, label %27

37: ; preds = %33
 %38 = inttoptr i64 %18 to ptr
 br label %39

39: ; preds = %27, %37, %17
 %40 = phi ptr [ %38, %37 ], [ null, %17 ], [ null, %27 ]
 %41 = icmp eq ptr %40, null
 br i1 %41, label %103, label %42

42: ; preds = %39
 %43 = getelementptr inbounds %struct.chunk, ptr %40, i64 0, i32 4
 %44 = load ptr, ptr %43, align 8
 %45 = ptrtoint ptr %44 to i64
 %46 = icmp ult i64 %11, %45
 br i1 %46, label %157, label %47

47: ; preds = %42
 %48 = sub i64 %11, %45
 %49 = load i32, ptr %40, align 8
 %50 = zext i32 %49 to i64
 %51 = udiv i64 %48, %50
 %52 = getelementptr inbounds %struct.chunk, ptr %40, i64 0, i32 2
 %53 = load i32, ptr %52, align 8
 %54 = zext i32 %53 to i64
 %55 = icmp ult i64 %51, %54
 br i1 %55, label %56, label %157

56: ; preds = %47
 %57 = getelementptr inbounds %struct.chunk, ptr %40, i64 0, i32 5
 %58 = load ptr, ptr %57, align 8
 %59 = lshr i64 %51, 3
 %60 = getelementptr inbounds i8, ptr %58, i64 %59
 %61 = load i8, ptr %60, align 1
 %62 = zext i8 %61 to i32
 %63 = trunc i64 %51 to i32
 %64 = and i32 %63, 7
 %65 = shl i32 1, %64
 %66 = and i32 %65, %62
 %67 = icmp eq i32 %66, 0
 br i1 %67, label %157, label %68

68: ; preds = %56
 %69 = getelementptr inbounds %struct.chunk, ptr %40, i64 0, i32 6
 %70 = load ptr, ptr %69, align 8
 %71 = getelementptr inbounds i8, ptr %70, i64 %59
 %72 = load i8, ptr %71, align 1
 %73 = zext i8 %72 to i32
 %74 = and i32 %65, %73
 %75 = icmp eq i32 %74, 0
 br i1 %75, label %76, label %157

76: ; preds = %68
 %77 = trunc i32 %65 to i8
 %78 = or i8 %72, %77
 store i8 %78, ptr %71, align 1
 %79 = load ptr, ptr %43, align 8
 %80 = ptrtoint ptr %79 to i64
 %81 = load i32, ptr %40, align 8
 %82 = zext i32 %81 to i64
 %83 = mul i64 %51, %82
 %84 = add i64 %83, %80
 %85 = load i64, ptr @mn, align 8
 %86 = add i64 %85, 2
 %87 = load i64, ptr @mcap, align 8
 %88 = icmp ugt i64 %86, %87
 br i1 %88, label %89, label %98

89: ; preds = %76
 %90 = icmp eq i64 %87, 0
 %91 = shl i64 %87, 1
 %92 = select i1 %90, i64 4096, i64 %91
 store i64 %92, ptr @mcap, align 8
 %93 = load ptr, ptr @mstack, align 8
 %94 = shl i64 %92, 3
 %95 = tail call ptr @realloc(ptr %93, i64 %94)
 store ptr %95, ptr @mstack, align 8
 %96 = icmp eq ptr %95, null
 br i1 %96, label %97, label %98

97: ; preds = %89
 tail call fastcc void @say(ptr @.nvgc.str.6)
 tail call void @_exit(i32 101)
 unreachable

98: ; preds = %76, %89
 %99 = load ptr, ptr @mstack, align 8
 %100 = add i64 %85, 1
 store i64 %100, ptr @mn, align 8
 %101 = getelementptr inbounds i64, ptr %99, i64 %85
 store i64 %84, ptr %101, align 8
 store i64 %86, ptr @mn, align 8
 %102 = getelementptr inbounds i64, ptr %99, i64 %100
 store i64 %82, ptr %102, align 8
 br label %157

103: ; preds = %39
 %104 = load i64, ptr @lcount, align 8
 %105 = icmp eq i64 %104, 0
 br i1 %105, label %121, label %106

106: ; preds = %103
 %107 = load ptr, ptr @larr, align 8
 br label %108

108: ; preds = %108, %106
 %109 = phi i64 [ 0, %106 ], [ %119, %108 ]
 %110 = phi i64 [ %104, %106 ], [ %118, %108 ]
 %111 = add i64 %110, %109
 %112 = lshr i64 %111, 1
 %113 = getelementptr inbounds %struct.large, ptr %107, i64 %112
 %114 = load ptr, ptr %113, align 8
 %115 = ptrtoint ptr %114 to i64
 %116 = icmp ult i64 %11, %115
 %117 = add i64 %112, 1
 %118 = select i1 %116, i64 %112, i64 %110
 %119 = select i1 %116, i64 %109, i64 %117
 %120 = icmp ult i64 %119, %118
 br i1 %120, label %108, label %121

121: ; preds = %108, %103
 %122 = phi i64 [ 0, %103 ], [ %119, %108 ]
 %123 = icmp eq i64 %122, 0
 br i1 %123, label %157, label %124

124: ; preds = %121
 %125 = load ptr, ptr @larr, align 8
 %126 = getelementptr %struct.large, ptr %125, i64 %122
 %127 = getelementptr %struct.large, ptr %126, i64 -1
 %128 = load ptr, ptr %127, align 8
 %129 = ptrtoint ptr %128 to i64
 %130 = getelementptr %struct.large, ptr %126, i64 -1, i32 1
 %131 = load i64, ptr %130, align 8
 %132 = add i64 %131, %129
 %133 = icmp ugt i64 %132, %11
 br i1 %133, label %134, label %157

134: ; preds = %124
 %135 = getelementptr %struct.large, ptr %126, i64 -1, i32 2
 %136 = load i64, ptr %135, align 8
 %137 = icmp eq i64 %136, 0
 br i1 %137, label %138, label %157

138: ; preds = %134
 store i64 1, ptr %135, align 8
 %139 = load i64, ptr @mn, align 8
 %140 = add i64 %139, 2
 %141 = load i64, ptr @mcap, align 8
 %142 = icmp ugt i64 %140, %141
 br i1 %142, label %143, label %152

143: ; preds = %138
 %144 = icmp eq i64 %141, 0
 %145 = shl i64 %141, 1
 %146 = select i1 %144, i64 4096, i64 %145
 store i64 %146, ptr @mcap, align 8
 %147 = load ptr, ptr @mstack, align 8
 %148 = shl i64 %146, 3
 %149 = tail call ptr @realloc(ptr %147, i64 %148)
 store ptr %149, ptr @mstack, align 8
 %150 = icmp eq ptr %149, null
 br i1 %150, label %151, label %152

151: ; preds = %143
 tail call fastcc void @say(ptr @.nvgc.str.6)
 tail call void @_exit(i32 101)
 unreachable

152: ; preds = %143, %138
 %153 = load ptr, ptr @mstack, align 8
 %154 = add i64 %139, 1
 store i64 %154, ptr @mn, align 8
 %155 = getelementptr inbounds i64, ptr %153, i64 %139
 store i64 %129, ptr %155, align 8
 store i64 %140, ptr @mn, align 8
 %156 = getelementptr inbounds i64, ptr %153, i64 %154
 store i64 %131, ptr %156, align 8
 br label %157

157: ; preds = %7, %42, %47, %56, %68, %98, %121, %124, %134, %152
 %158 = add i64 %8, 8
 %159 = icmp ugt i64 %158, %1
 br i1 %159, label %160, label %7

160: ; preds = %157, %2
 ret void
}

; Function Attrs: 

; Function Attrs: 

; Function Attrs: memory(argmem: read)

; Function Attrs: nocallback memory(argmem: write)

; Function Attrs: 
declare i32 @posix_memalign(ptr , i64 , i64 ) 

; Function Attrs: nocallback memory(none)

; Function Attrs: nocallback memory(none)

; Function Attrs: nocallback memory(inaccessiblemem: write)
declare void @llvm.assume(i1 )




