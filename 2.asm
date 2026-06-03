.MODEL SMALL
.STACK 100H
.DATA
    msg1    DB 'Nhap so luong phan tu cua mang (N): $'
    msg2    DB 13, 10, 'Nhap cac phan tu (cach nhau bang Enter):', 13, 10, '$'
    msg3    DB 13, 10, 'Nhap so chia X: $'
    msgRes  DB 13, 10, 'So luong so chia het cho X la: $'
    
    array   DW 100 DUP(0)  ; Mang luu toi da 100 so nguyen
    n       DW 0           ; So luong phan tu thuc te
    x       DW 0           ; So chia X
    count   DW 0           ; Bien dem ket qua

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; --- 1. NHAP SO LUONG PHAN TU N ---
    LEA DX, msg1
    MOV AH, 9
    INT 21H
    CALL INPUT_NUM
    MOV n, AX

    ; --- 2. NHAP MANG N SO NGUYEN ---
    LEA DX, msg2
    MOV AH, 9
    INT 21H
    
    MOV CX, n
    LEA SI, array
NHAP_MANG_LOOP:
    PUSH CX             ; Cat CX vi INPUT_NUM co the lam thay doi CX
    CALL INPUT_NUM
    MOV [SI], AX        ; Luu so vua nhap vao mang
    ADD SI, 2           ; Vi la mang DW (Word = 2 bytes) nen +2
    POP CX
    LOOP NHAP_MANG_LOOP

    ; --- 3. NHAP SO CHIA X ---
    LEA DX, msg3
    MOV AH, 9
    INT 21H
    CALL INPUT_NUM
    MOV x, AX

    ; --- 4. DEM SO CHIA HET CHO X ---
    MOV CX, n
    LEA SI, array
    MOV BX, x           ; BX lam so chia
    MOV AX, 0
    MOV count, 0        ; Khoi tao bien dem = 0

DEM_LOOP:
    MOV AX, [SI]        ; Lay so tu mang vao AX
    MOV DX, 0           ; Xoa DX truoc khi chia (vi DX:AX chia BX)
    DIV BX              ; Thuong o AX, So du o DX
    
    CMP DX, 0           ; Kiem tra so du co bang 0 (chia het)?
    JNE TIEP_TUC        ; Neu khong bang 0 thi bo qua
    INC count           ; Neu bang 0 thi tang bien dem
    
TIEP_TUC:
    ADD SI, 2           ; Chuyen sang phan tu tiep theo
    LOOP DEM_LOOP

    ; --- 5. IN KET QUA ---
    LEA DX, msgRes
    MOV AH, 9
    INT 21H
    
    MOV AX, count
    CALL OUTPUT_NUM      ; In gia tri cua count ra man hinh

    ; Thoat chuong trinh
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =======================================================
; CHUONG TRINH CON: NHAP MOT SO NGUYEN (Luu ket qua vao AX)
; =======================================================
INPUT_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    
    MOV BX, 0
INPUT_LOOP:
    MOV AH, 1
    INT 21H
    CMP AL, 13          ; Neu la Enter thi dung nhap
    JE  DONE_INPUT
    CMP AL, ' '         ; Neu la khoang trang thi cung dung (nhap nhieu so tren 1 hang)
    JE  DONE_INPUT
    
    SUB AL, '0'
    MOV AH, 0
    MOV CX, AX
    
    MOV AX, BX
    MOV DX, 10
    MUL DX
    ADD AX, CX
    MOV BX, AX
    JMP INPUT_LOOP
    
DONE_INPUT:
    MOV AX, BX          ; Tra ket qua ve AX
    POP DX
    POP CX
    POP BX
    RET
INPUT_NUM ENDP

; =======================================================
; CHUONG TRINH CON: IN MOT SO NGUYEN TU AX RA MAN HINH
; =======================================================
OUTPUT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    CMP AX, 0
    JNE BND_START
    MOV DL, '0'         ; Neu AX = 0 thi in luon ky tu '0'
    MOV AH, 2
    INT 21H
    JMP DONE_OUTPUT

BND_START:
    MOV CX, 0           ; Bien dem so chu so
    MOV BX, 10
TACH_SO:
    CMP AX, 0
    JE  IN_SO
    MOV DX, 0
    DIV BX              ; Chia cho 10 de lay chu so hang don vi (o DX)
    PUSH DX             ; Day chu so vao Stack (vi bi tach tu phai qua trai)
    INC CX              ; Tang so luong chu so
    JMP TACH_SO
    
IN_SO:
    POP DX              ; Lay chu so ra (tu trai qua phai)
    ADD DL, '0'         ; Chuyen thanh mã ASCII
    MOV AH, 2
    INT 21H
    LOOP IN_SO
    
DONE_OUTPUT:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
OUTPUT_NUM ENDP

END MAIN