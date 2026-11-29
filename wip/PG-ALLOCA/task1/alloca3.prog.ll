define  i64 @A193(ptr %tinfo, i64 %R204) {
A11:
    %R-6 = and i64 %R204, 1
    %R-10 = icmp eq i64 %R-6, 0
    br i1 %R-10, label %A9, label %A10

A10:
    %R-14 = ashr i64 %R204, 1
    switch i64 %R-14, label %A1 [i64 0, label %A1 ]

A9:
    %R-18 = sub i64 %R204, 8
    %R-22 = inttoptr i64 %R-18 to i64*
    %R-580 = load   i64, i64* %R-22 
    %R-26 = and i64 %R-580, 1023
    switch i64 %R-26, label %A1 [i64 0, label %A6 ]

A1:
    %R-30 = shl i64 0, 1
    %R205 = or i64 %R-30, 1
    ret i64 %R205

A6:
    %R-34 = inttoptr i64 %R204 to i64*
    %R-38 = getelementptr i64, i64* %R-34, i64 0
    %R206 = load   i64, i64* %R-38 
    %R207 = call  i64 @A193(ptr  %tinfo, i64  %R206) 
    %R-49 = alloca [1 x i64]
    %R-73 = alloca {ptr, ptr, ptr}
    %R-42 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-101 = load   i64*, i64* %R-42 
    %R-46 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 1
    %R-133 = load   i64*, i64* %R-46 
    %R-50 = ptrtoint i64* %R-133 to i64
    %R-54 = ptrtoint i64* %R-101 to i64
    %R-169 = sub i64 %R-50, %R-54
    %R-209 = icmp uge i64 %R-169, 32
    br i1 %R-209, label %A8, label %A7

A7:
    %R-58 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    store   i64 %R207, ptr %R-58 
    %R-62 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 1
    %R-66 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 0
    store   ptr %R-62, ptr %R-66 
    %R-70 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    %R-74 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 1
    store   ptr %R-70, ptr %R-74 
    %R-78 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-409 = load   ptr, ptr %R-78 
    %R-82 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 2
    store   ptr %R-409, ptr %R-82 
    %R-86 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-73, ptr %R-86 
    %R-90 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 5
    store   i64 4, i64* %R-90 
    call  void @garbage_collect(ptr  %tinfo) 
    %R-94 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    %R-2018029 = load   i64, ptr %R-94 
    %R-98 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-409, ptr %R-98 
    br label %A8

A8:
    %R-8036029 = phi i64 [ %R207, %A6 ], [ %R-2018029, %A7 ]
    %R-102 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-253 = load   i64*, i64* %R-102 
    %R-106 = getelementptr i64, i64* %R-253, i64 0
    store   i64 1024, i64* %R-106 
    %R-301 = getelementptr i64, i64* %R-253, i64 1
    %R-110 = getelementptr i64, i64* %R-301, i64 0
    store   i64 %R-8036029, i64* %R-110 
    %R208 = ptrtoint i64* %R-301 to i64
    %R-353 = getelementptr i64, i64* %R-253, i64 2
    %R-114 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-353, i64* %R-114 
    br label %A5

A5:
    %R-118 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-297 = load   i64*, i64* %R-118 
    %R-122 = getelementptr i64, i64* %R-297, i64 0
    store   i64 1024, i64* %R-122 
    %R-349 = getelementptr i64, i64* %R-297, i64 1
    %R-126 = getelementptr i64, i64* %R-349, i64 0
    store   i64 %R208, i64* %R-126 
    %R209 = ptrtoint i64* %R-349 to i64
    %R-405 = getelementptr i64, i64* %R-297, i64 2
    %R-130 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-405, i64* %R-130 
    ret i64 %R209
}

define  i64 @A194(ptr %tinfo, i64 %R210, i64 %R211) {
A3:
    %R-6 = shl i64 0, 1
    %R212 = or i64 %R-6, 1
    %R-21 = alloca [1 x i64]
    %R-37 = alloca {ptr, ptr, ptr}
    %R-10 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-57 = load   i64*, i64* %R-10 
    %R-14 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 1
    %R-81 = load   i64*, i64* %R-14 
    %R-18 = ptrtoint i64* %R-81 to i64
    %R-22 = ptrtoint i64* %R-57 to i64
    %R-109 = sub i64 %R-18, %R-22
    %R-141 = icmp uge i64 %R-109, 24
    br i1 %R-141, label %A5, label %A4

A4:
    %R-26 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    store   i64 %R212, ptr %R-26 
    %R-30 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 1
    %R-34 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 0
    store   ptr %R-30, ptr %R-34 
    %R-38 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-42 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 1
    store   ptr %R-38, ptr %R-42 
    %R-46 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-309 = load   ptr, ptr %R-46 
    %R-50 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 2
    store   ptr %R-309, ptr %R-50 
    %R-54 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-37, ptr %R-54 
    %R-58 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 5
    store   i64 3, i64* %R-58 
    call  void @garbage_collect(ptr  %tinfo) 
    %R-62 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-2010009 = load   i64, ptr %R-62 
    %R-66 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-309, ptr %R-66 
    br label %A5

A5:
    %R-8020009 = phi i64 [ %R212, %A3 ], [ %R-2010009, %A4 ]
    %R-70 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-177 = load   i64*, i64* %R-70 
    %R-74 = getelementptr i64, i64* %R-177, i64 0
    store   i64 2048, i64* %R-74 
    %R-217 = getelementptr i64, i64* %R-177, i64 1
    %R-78 = ptrtoint ptr @A194 to i64
    %R-82 = getelementptr i64, i64* %R-217, i64 0
    store   i64 %R-78, i64* %R-82 
    %R-86 = getelementptr i64, i64* %R-217, i64 1
    store   i64 %R-8020009, i64* %R-86 
    %R213 = ptrtoint i64* %R-217 to i64
    %R-261 = getelementptr i64, i64* %R-177, i64 3
    %R-90 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-261, i64* %R-90 
    br label %A2

A2:
    ret i64 %R213
}

define  i64 @A196(ptr %tinfo, i64 %R219, i64 %R220) {
A8:
    %R-21 = alloca [1 x i64]
    %R-37 = alloca {ptr, ptr, ptr}
    %R-6 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    store   i64 %R220, ptr %R-6 
    %R-10 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 1
    %R-14 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 0
    store   ptr %R-10, ptr %R-14 
    %R-18 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-22 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 1
    store   ptr %R-18, ptr %R-22 
    %R-26 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-57 = load   ptr, ptr %R-26 
    %R-30 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 2
    store   ptr %R-57, ptr %R-30 
    %R-34 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-37, ptr %R-34 
    %R222 = call  i64 @A193(ptr  %tinfo, i64  %R219) 
    %R-38 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-2010009 = load   i64, ptr %R-38 
    %R-42 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-57, ptr %R-42 
    %R-33 = alloca [2 x i64]
    %R-53 = alloca {ptr, ptr, ptr}
    %R-46 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 0
    store   i64 %R-2010009, ptr %R-46 
    %R-50 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 1
    store   i64 %R222, ptr %R-50 
    %R-54 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 2
    %R-58 = getelementptr {ptr, ptr, ptr}, ptr %R-53, i32 0, i32 0
    store   ptr %R-54, ptr %R-58 
    %R-62 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 0
    %R-66 = getelementptr {ptr, ptr, ptr}, ptr %R-53, i32 0, i32 1
    store   ptr %R-62, ptr %R-66 
    %R-70 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-77 = load   ptr, ptr %R-70 
    %R-74 = getelementptr {ptr, ptr, ptr}, ptr %R-53, i32 0, i32 2
    store   ptr %R-77, ptr %R-74 
    %R-78 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-53, ptr %R-78 
    %R224 = call  i64 @A193(ptr  %tinfo, i64  %R222) 
    %R-82 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 0
    %R-2014017 = load   i64, ptr %R-82 
    %R-86 = getelementptr [2 x i64], ptr %R-33, i32 0, i64 1
    %R-2018033 = load   i64, ptr %R-86 
    %R-90 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-77, ptr %R-90 
    %R-94 = and i64 %R-2014017, 1
    %R-98 = icmp eq i64 %R-94, 0
    br i1 %R-98, label %A6, label %A7

A7:
    %R-102 = ashr i64 %R-2014017, 1
    switch i64 %R-102, label %A3 [i64 0, label %A3 ]

A6:
    %R-106 = sub i64 %R-2014017, 8
    %R-110 = inttoptr i64 %R-106 to i64*
    %R-388 = load   i64, i64* %R-110 
    %R-114 = and i64 %R-388, 1023
    switch i64 %R-114, label %A3 [i64 0, label %A5 ]

A3:
    %R-196 = call  i64 @A200(ptr  %tinfo, i64  %R224, i64  %R-2018033) 
    ret i64 %R-196

A5:
    %R-118 = inttoptr i64 %R-2014017 to i64*
    %R-122 = getelementptr i64, i64* %R-118, i64 0
    %R226 = load   i64, i64* %R-122 
    %R-69 = alloca [1 x i64]
    %R-97 = alloca {ptr, ptr, ptr}
    %R-126 = getelementptr [1 x i64], ptr %R-69, i32 0, i64 0
    store   i64 %R226, ptr %R-126 
    %R-130 = getelementptr [1 x i64], ptr %R-69, i32 0, i64 1
    %R-134 = getelementptr {ptr, ptr, ptr}, ptr %R-97, i32 0, i32 0
    store   ptr %R-130, ptr %R-134 
    %R-138 = getelementptr [1 x i64], ptr %R-69, i32 0, i64 0
    %R-142 = getelementptr {ptr, ptr, ptr}, ptr %R-97, i32 0, i32 1
    store   ptr %R-138, ptr %R-142 
    %R-146 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-129 = load   ptr, ptr %R-146 
    %R-150 = getelementptr {ptr, ptr, ptr}, ptr %R-97, i32 0, i32 2
    store   ptr %R-129, ptr %R-150 
    %R-154 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-97, ptr %R-154 
    %R228 = call  i64 @A202(ptr  %tinfo, i64  %R-2018033, i64  %R224) 
    %R-158 = getelementptr [1 x i64], ptr %R-69, i32 0, i64 0
    %R-2022045 = load   i64, ptr %R-158 
    %R-162 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-129, ptr %R-162 
    %R-324 = call  i64 @A196(ptr  %tinfo, i64  %R228, i64  %R-2022045) 
    ret i64 %R-324
}

define  i64 @A200(ptr %tinfo, i64 %R242, i64 %R243) {
A10:
    %R-6 = and i64 %R243, 1
    %R-10 = icmp eq i64 %R-6, 0
    br i1 %R-10, label %A8, label %A9

A9:
    %R-14 = ashr i64 %R243, 1
    switch i64 %R-14, label %A1 [i64 0, label %A1 ]

A8:
    %R-18 = sub i64 %R243, 8
    %R-22 = inttoptr i64 %R-18 to i64*
    %R-516 = load   i64, i64* %R-22 
    %R-26 = and i64 %R-516, 1023
    switch i64 %R-26, label %A1 [i64 0, label %A5 ]

A1:
    ret i64 %R242

A5:
    %R-30 = inttoptr i64 %R243 to i64*
    %R-34 = getelementptr i64, i64* %R-30, i64 0
    %R244 = load   i64, i64* %R-34 
    %R245 = call  i64 @A200(ptr  %tinfo, i64  %R242, i64  %R244) 
    %R-49 = alloca [1 x i64]
    %R-73 = alloca {ptr, ptr, ptr}
    %R-38 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-101 = load   i64*, i64* %R-38 
    %R-42 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 1
    %R-133 = load   i64*, i64* %R-42 
    %R-46 = ptrtoint i64* %R-133 to i64
    %R-50 = ptrtoint i64* %R-101 to i64
    %R-169 = sub i64 %R-46, %R-50
    %R-209 = icmp uge i64 %R-169, 16
    br i1 %R-209, label %A7, label %A6

A6:
    %R-54 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    store   i64 %R245, ptr %R-54 
    %R-58 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 1
    %R-62 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 0
    store   ptr %R-58, ptr %R-62 
    %R-66 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    %R-70 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 1
    store   ptr %R-66, ptr %R-70 
    %R-74 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-409 = load   ptr, ptr %R-74 
    %R-78 = getelementptr {ptr, ptr, ptr}, ptr %R-73, i32 0, i32 2
    store   ptr %R-409, ptr %R-78 
    %R-82 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-73, ptr %R-82 
    %R-86 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 5
    store   i64 2, i64* %R-86 
    call  void @garbage_collect(ptr  %tinfo) 
    %R-90 = getelementptr [1 x i64], ptr %R-49, i32 0, i64 0
    %R-2018029 = load   i64, ptr %R-90 
    %R-94 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-409, ptr %R-94 
    br label %A7

A7:
    %R-8036029 = phi i64 [ %R245, %A5 ], [ %R-2018029, %A6 ]
    %R-98 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-253 = load   i64*, i64* %R-98 
    %R-102 = getelementptr i64, i64* %R-253, i64 0
    store   i64 1024, i64* %R-102 
    %R-301 = getelementptr i64, i64* %R-253, i64 1
    %R-106 = getelementptr i64, i64* %R-301, i64 0
    store   i64 %R-8036029, i64* %R-106 
    %R246 = ptrtoint i64* %R-301 to i64
    %R-353 = getelementptr i64, i64* %R-253, i64 2
    %R-110 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-353, i64* %R-110 
    br label %A4

A4:
    ret i64 %R246
}

define  i64 @A202(ptr %tinfo, i64 %R252, i64 %R253) {
A9:
    %R-6 = and i64 %R253, 1
    %R-10 = icmp eq i64 %R-6, 0
    br i1 %R-10, label %A7, label %A8

A8:
    %R-14 = ashr i64 %R253, 1
    switch i64 %R-14, label %A1 [i64 0, label %A1 ]

A7:
    %R-18 = sub i64 %R253, 8
    %R-22 = inttoptr i64 %R-18 to i64*
    %R-452 = load   i64, i64* %R-22 
    %R-26 = and i64 %R-452, 1023
    switch i64 %R-26, label %A1 [i64 0, label %A6 ]

A1:
    ret i64 %R253

A6:
    %R-30 = inttoptr i64 %R253 to i64*
    %R-34 = getelementptr i64, i64* %R-30, i64 0
    %R254 = load   i64, i64* %R-34 
    %R-38 = and i64 %R252, 1
    %R-42 = icmp eq i64 %R-38, 0
    br i1 %R-42, label %A4, label %A5

A5:
    %R-46 = ashr i64 %R252, 1
    switch i64 %R-46, label %A2 [i64 0, label %A2 ]

A4:
    %R-50 = sub i64 %R252, 8
    %R-54 = inttoptr i64 %R-50 to i64*
    %R-260 = load   i64, i64* %R-54 
    %R-58 = and i64 %R-260, 1023
    switch i64 %R-58, label %A2 [i64 0, label %A3 ]

A2:
    ret i64 %R253

A3:
    %R-62 = inttoptr i64 %R252 to i64*
    %R-66 = getelementptr i64, i64* %R-62, i64 0
    %R255 = load   i64, i64* %R-66 
    %R-196 = call  i64 @A202(ptr  %tinfo, i64  %R255, i64  %R254) 
    ret i64 %R-196
}

define  i64 @certirocq_main(ptr %tinfo) {
A6:
    %R-6 = shl i64 0, 1
    %R256 = or i64 %R-6, 1
    %R-21 = alloca [1 x i64]
    %R-37 = alloca {ptr, ptr, ptr}
    %R-10 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-57 = load   i64*, i64* %R-10 
    %R-14 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 1
    %R-81 = load   i64*, i64* %R-14 
    %R-18 = ptrtoint i64* %R-81 to i64
    %R-22 = ptrtoint i64* %R-57 to i64
    %R-109 = sub i64 %R-18, %R-22
    %R-141 = icmp uge i64 %R-109, 64
    br i1 %R-141, label %A8, label %A7

A7:
    %R-26 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    store   i64 %R256, ptr %R-26 
    %R-30 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 1
    %R-34 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 0
    store   ptr %R-30, ptr %R-34 
    %R-38 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-42 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 1
    store   ptr %R-38, ptr %R-42 
    %R-46 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    %R-309 = load   ptr, ptr %R-46 
    %R-50 = getelementptr {ptr, ptr, ptr}, ptr %R-37, i32 0, i32 2
    store   ptr %R-309, ptr %R-50 
    %R-54 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-37, ptr %R-54 
    %R-58 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 5
    store   i64 8, i64* %R-58 
    call  void @garbage_collect(ptr  %tinfo) 
    %R-62 = getelementptr [1 x i64], ptr %R-21, i32 0, i64 0
    %R-2010009 = load   i64, ptr %R-62 
    %R-66 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 4
    store   ptr %R-309, ptr %R-66 
    br label %A8

A8:
    %R-8020009 = phi i64 [ %R256, %A6 ], [ %R-2010009, %A7 ]
    %R-70 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-177 = load   i64*, i64* %R-70 
    %R-74 = getelementptr i64, i64* %R-177, i64 0
    store   i64 1024, i64* %R-74 
    %R-217 = getelementptr i64, i64* %R-177, i64 1
    %R-78 = getelementptr i64, i64* %R-217, i64 0
    store   i64 %R-8020009, i64* %R-78 
    %R257 = ptrtoint i64* %R-217 to i64
    %R-261 = getelementptr i64, i64* %R-177, i64 2
    %R-82 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-261, i64* %R-82 
    br label %A5

A5:
    %R-86 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-213 = load   i64*, i64* %R-86 
    %R-90 = getelementptr i64, i64* %R-213, i64 0
    store   i64 1024, i64* %R-90 
    %R-257 = getelementptr i64, i64* %R-213, i64 1
    %R-94 = getelementptr i64, i64* %R-257, i64 0
    store   i64 %R257, i64* %R-94 
    %R258 = ptrtoint i64* %R-257 to i64
    %R-305 = getelementptr i64, i64* %R-213, i64 2
    %R-98 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-305, i64* %R-98 
    %R-102 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-253 = load   i64*, i64* %R-102 
    %R-106 = getelementptr i64, i64* %R-253, i64 0
    store   i64 1024, i64* %R-106 
    %R-301 = getelementptr i64, i64* %R-253, i64 1
    %R-110 = getelementptr i64, i64* %R-301, i64 0
    store   i64 %R258, i64* %R-110 
    %R259 = ptrtoint i64* %R-301 to i64
    %R-353 = getelementptr i64, i64* %R-253, i64 2
    %R-114 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-353, i64* %R-114 
    %R-118 = shl i64 0, 1
    %R261 = or i64 %R-118, 1
    %R-122 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    %R-297 = load   i64*, i64* %R-122 
    %R-126 = getelementptr i64, i64* %R-297, i64 0
    store   i64 1024, i64* %R-126 
    %R-349 = getelementptr i64, i64* %R-297, i64 1
    %R-130 = getelementptr i64, i64* %R-349, i64 0
    store   i64 %R261, i64* %R-130 
    %R262 = ptrtoint i64* %R-349 to i64
    %R-405 = getelementptr i64, i64* %R-297, i64 2
    %R-134 = getelementptr {i64*, i64*, i64*, [1024 x i64], i64*, i64}, ptr %tinfo, i32 0, i32 0
    store   i64* %R-405, i64* %R-134 
    %R-324 = call  i64 @A196(ptr  %tinfo, i64  %R262, i64  %R259) 
    ret i64 %R-324
}

