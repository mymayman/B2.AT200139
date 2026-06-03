.MODEL SMALL
.STACK 100H
.DATA
    msg1    DB 'Nhap vao mot chuoi: $'
    msg2    DB 13, 10, 'Chuoi sau khi chuyen thanh in thuong: $'
    
    ; Khai bao cau truc bo dem de nhap chuoi bang ham 0AH cua INT 21H
    strBuf  DB 100     ; Luong ky tu toi da co do dai 100
            DB ?       ; Noi DOS se luu so ky tu thuc te vua nhap
            DB 100 DUP(?); Noi luu chuoi ky tu thuc te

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
    MOV AH, 0AH         ; Ham nhap chuoi co kiem soat do dai
    INT 21H

    ; --- 3. XU LY CHUYEN HOA THANH THUONG ---
    ; Lay so luong ky tu thuc te da nhap vao thanh ghi CX de lam vong lap
    MOV CL, [strBuf + 1]
    MOV CH, 0           ; Xoa CH de CX tro thanh 16-bit dung nghia
    
    JCXZ IN_KET_QUA     ; Neu chuoi rong (CX = 0) thi nhay thang den in ket qua
    
    LEA SI, [strBuf + 2]; Dua con tro SI vao ky tu dau tien cua chuoi thuc te

XU_LY_LOOP:
    MOV AL, [SI]        ; Lay ky tu hien tai vao AL
    
    ; Kiem tra xem ky tu co nam trong khoang tu 'A' den 'Z' khong?
    CMP AL, 'A'
    JB  TIEP_TUC        ; Neu nho hon 'A', bo qua khong xu ly
    CMP AL, 'Z'
    JA  TIEP_TUC        ; Neu lon hon 'Z', bo qua khong xu ly
    
    ; Neu dung la chu in HOA, tien hanh doi thanh chu thuong
    ADD AL, 32          ; Hoac co the dung lenh: OR AL, 20H
    MOV [SI], AL        ; Luu ky tu da doi nguoc tro lai chuoi

TIEP_TUC:
    INC SI              ; Chuyen sang ky tu tiep theo
    LOOP XU_LY_LOOP     ; Giam CX va lap lai den khi het chuoi

IN_KET_QUA:
    ; Dat ky tu ket thuc chuoi '$' vao cuoi chuoi thuc te de dung ham 9 in ra
    MOV BL, [strBuf + 1]
    MOV BH, 0
    MOV [strBuf + 2 + BX], '$'

    ; --- 4. IN CHUOI KET QUA ---
    LEA DX, msg2
    MOV AH, 9
    INT 21H
    
    LEA DX, [strBuf + 2]; In chuoi bat dau tu ky tu thuc te dau tien
    MOV AH, 9
    INT 21H

    ; Thoat chuong trinh
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN