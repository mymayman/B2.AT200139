.MODEL SMALL
.STACK 100H         ; Khoi tao Stack dung luong 256 bytes
.DATA
    msg1    DB 'Nhap vao mot chuoi: $'
    msg2    DB 13, 10, 'Chuoi sau khi dao nguoc la: $'
    
    ; Cau truc bo dem nhap chuoi (Hamp 0AH)
    strBuf  DB 100     ; Do dai toi da
            DB ?       ; Noi luu do dai thuc te sau khi nhap
            DB 100 DUP(?); Noi luu cac ky tu thuc te

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; --- 1. THONG BAO NHAP CHUOI ---
    LEA DX, msg1
    MOV AH, 9
    INT 21H

    ; --- 2. NHAP CHUOI TU BAN PHIM ---
    LEA DX, strBuf
    MOV AH, 0AH         ; Ham nhap chuoi co kiem soat
    INT 21H

    ; --- 3. DAY CAC KY TU VAO STACK (PUSH) ---
    MOV CL, [strBuf + 1]; Lay do dai thuc te cua chuoi vao CL
    MOV CH, 0           ; Xoa CH de CX chua dung do dai 16-bit
    
    JCXZ IN_KET_QUA     ; Neu chuoi rong (CX = 0) thi bo qua, nhay den in luon
    
    LEA SI, [strBuf + 2]; Dua SI tro vao ky tu dau tien cua chuoi
    
PUSH_LOOP:
    MOV AL, [SI]        ; Lay ky tu hien tai vao AL
    MOV AH, 0           ; Xoa AH vi lenh PUSH trong x86 bat buoc phai dung thanh ghi 16-bit (AX)
    PUSH AX             ; Day ca thanh ghi AX (chua ky tu o AL) vao Stack
    INC SI              ; Chuyen sang ky tu tiep theo
    LOOP PUSH_LOOP      ; Lap lai den khi day het chuoi vao Stack

    ; --- 4. LAY CAC KY TU RA KHOI STACK (POP) ---
    MOV CL, [strBuf + 1]; Nap lai do dai chuoi vao CX de lam vong lap POP
    LEA SI, [strBuf + 2]; Dua SI quay lai vi tri dau chuoi de ghi de ket qua
    
POP_LOOP:
    POP AX              ; Lay tu Stack ra thanh ghi AX (ky tu vao sau se ra truoc)
    MOV [SI], AL        ; Ghi ky tu (nam o AL) de vao vi tri SI hien tai
    INC SI              ; Tang SI de chuan bi cho ky tu tiep theo
    LOOP POP_LOOP       ; Lap lai cho den khi rut het Stack

IN_KET_QUA:
    ; Them ky tu '$' vao cuoi chuoi de dung ham hien thi chuoi (Ham 9)
    MOV BL, [strBuf + 1]
    MOV BH, 0
    MOV [strBuf + 2 + BX], '$'

    ; --- 5. IN CHUOI KET QUA ---
    LEA DX, msg2
    MOV AH, 9
    INT 21H
    
    LEA DX, [strBuf + 2]; In chuoi bat dau tu ky tu dau tien
    MOV AH, 9
    INT 21H

    ; Thoat chuong trinh
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN