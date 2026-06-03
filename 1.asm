.DATA
    msg1    DB 'Nhap phan so cua Ma Sinh Vien: $'
    msgBin  DB 13, 10, 'Dang Nhi phan (Bin): $'
    msgHex  DB 13, 10, 'Dang Thap luc phan (Hex): $'
    
    num     DW 0        ; Bien luu gia tri so cua MSV
    hexStr  DB '0123456789ABCDEF' ; Bang tra cuu ky tu Hex

.CODE
MAIN PROC
    ; Khoi tao doan du lieu
    MOV AX, @DATA
    MOV DS, AX

    ; --- 1. HIEN THI THONG BAO NHAP ---
    LEA DX, msg1
    MOV AH, 9
    INT 21H

    ; --- 2. NHAP SO TU BAN PHIM ---
    MOV CX, 0       ; Xoa CX de luu ket qua tam
NHAP_LOOP:
    MOV AH, 1       ; Ham nhap 1 ky tu
    INT 21H
    
    CMP AL, 13      ; Kiem tra phim Enter (ASCII 13)
    JE  END_NHAP
    
    ; Chuyen ky tu ASCII thanh so (vi du: '5' -> 5)
    SUB AL, '0'
    MOV AH, 0
    MOV BX, AX      ; Luu chu so vua nhap vao BX
    
    ; Cong thuc: num = num * 10 + chu_so_moi
    MOV AX, num
    MOV DX, 10
    MUL DX          ; AX = AX * 10
    ADD AX, BX      ; Cong chu so moi vao
    MOV num, AX     ; Luu lai vao bien num
    JMP NHAP_LOOP

END_NHAP:

    ; --- 3. IN RA DANG NHI PHAN (BIN) ---
    LEA DX, msgBin
    MOV AH, 9
    INT 21H
    
    MOV BX, num
    MOV CX, 16      ; Vong lap 16 bit (vi num la word - 16 bit)
PRINT_BIN:
    ROL BX, 1       ; Quay trai BX 1 bit, bit cao nhat se vao co Carry (CF)
    JC  PRINT_ONE   ; Neu CF = 1 thi nhay den in so 1
    
    ; In so 0
    MOV DL, '0'
    JMP DISPLAY_BIT
PRINT_ONE:
    MOV DL, '1'
DISPLAY_BIT:
    MOV AH, 2       ; Ham in 1 ky tu
    INT 21H
    LOOP PRINT_BIN

    ; --- 4. IN RA DANG THAP LUC PHAN (HEX) ---
    LEA DX, msgHex
    MOV AH, 9
    INT 21H
    
    MOV BX, num
    MOV CX, 4       ; 16 bit co 4 ky tu Hex (moi ky tu 4 bit)
PRINT_HEX:
    ; Lay 4 bit cao nhat cua BX bang cach quay trai 4 lan
    ROL BX, 4
    MOV AX, BX
    AND AX, 000Fh   ; Giu lai 4 bit thap nhat cua AX sau khi quay
    
    ; Tra bang hexStr de lay ky tu tuong ung
    LEA SI, hexStr
    ADD SI, AX      ; Tro den vi tri ky tu dung
    MOV DL, [SI]    ; Lay ky tu do ra DL
    
    MOV AH, 2       ; Ham in 1 ky tu
    PUSH BX         ; Cat BX vao Stack de tranh bi ghi de
    INT 21H
    POP BX          ; Khoi phuc lai BX cho vong lap sau
    LOOP PRINT_HEX

    ; --- TERMINATE PROGRAM ---
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN