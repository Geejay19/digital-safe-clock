---

# 🔐 Digital Safe‑Lock System  
![Status](https://img.shields.io/badge/Status-Completed-2ecc71?style=for-the-badge)
![Project](https://img.shields.io/badge/Project-Digital%20Safe%20Lock-5faaa1?style=for-the-badge)
![Language](https://img.shields.io/badge/SystemVerilog-HDL-blue?style=for-the-badge)
![Category](https://img.shields.io/badge/Design-FSM%20%7C%20AXI%20P2S%20Converter-orange?style=for-the-badge)
![Tools](https://img.shields.io/badge/Tools-EDA%20Playground%20%7C%20VS%20Code-6f42c1?style=for-the-badge)

---

## 🧩 Overview

This project implements a **Digital Safe‑Lock System** using SystemVerilog, designed to authenticate a 4‑bit security code using a combination of:

- **AXI‑style Parallel‑to‑Serial (P2S) data conversion**
- **Finite State Machines (FSMs)** — both **Mealy** and **Moore** versions
- **Bit‑by‑bit verification logic**
- **Unlock/Incorrect signaling**

The system ensures secure access by serializing the 4‑bit passcode and validating each bit through a state machine.  
Only when the full sequence matches the predefined code (`1011`) does the safe unlock.

This project demonstrates strong digital design skills, including RTL design, FSM modeling, modular architecture, and simulation‑based verification.

---

# 🧱 System Architecture

The safe‑lock system consists of three main components:

### **1. Parallel‑to‑Serial Converter (P2S)**
- Accepts a **4‑bit parallel input**
- Converts it into a **serial bitstream** using a shift‑register mechanism
- Follows an AXI‑style handshake (`par_valid`, `par_ready`, `ser_valid`, `ser_ready`)
- Outputs one bit per clock cycle

### **2. Finite State Machine (FSM)**
Two versions are implemented:

#### **Moore Machine**
- Output depends only on the current state  
- Moves through states as each serial bit arrives  
- Generates:
  - `output_valid`
  - `output` (correct/incorrect)

- **State Diagram of Moore Machine**
  <img width="1392" height="983" alt="State-diagram-moore-machine" src="https://github.com/user-attachments/assets/2c0da8d5-25b0-4c2b-8eb3-edbda58a0579" />


#### **Mealy Machine**
- Output depends on **state + input**
- Responds faster to incorrect bits
- Immediately flags incorrect sequences

- **State Diagram of Mealy Machine**
  <img width="1374" height="948" alt="State-diagram-mealy-machine" src="https://github.com/user-attachments/assets/6348cbac-df8d-4624-89d6-7322da66634f" />


Both FSMs:
- Validate the 4‑bit sequence `1011`
- Stop checking further bits once an incorrect bit is detected
- Produce:
  - **Unlock signal** (correct code)
  - **Incorrect signal** (wrong code)

### **3. Top‑Level Integration**
The top module connects:
- P2S converter  
- FSM (Mealy or Moore)

It performs:
1. Parallel input → serialized bitstream  
2. Bit‑by‑bit verification  
3. Unlock decision  

---

# 🧪 Testbenches & Verification

Each module includes a dedicated testbench:

### ✔ Parallel‑to‑Serial Converter  
- Tested with **10 different 4‑bit inputs**  
- Verified correct serialization order  

### ✔ FSM (Mealy & Moore)  
- Tested with valid and invalid sequences  
- Verified state transitions and output behavior  

### ✔ Integrated System  
- Full system simulation  
- Validates correct unlock behavior  
- Ensures incorrect sequences are rejected immediately  

---

# 📸 Simulation Screenshots

- **Parallel‑to‑Serial (P2S) testbench result**  
  <img width="1317" height="286" alt="testbench par2ser" src="https://github.com/user-attachments/assets/58208b54-bfad-4b83-a345-f7f57b4cd9dc" />


- **Moore Machine testbench result**  
<img width="1320" height="267" alt="Moore FSM testbench" src="https://github.com/user-attachments/assets/2598e536-0986-4f22-8914-dc9e9d397df5" />

---

# 📂 Suggested Project Structure

```
/Digital-Safe-Lock
│
├── p2s_converter.sv
├── p2s_converter_tb.sv
│
├── mealy_fsm.sv
├── moore_fsm.sv
├── fsm_tb.sv
│
├── top_module.sv
├── top_module_tb.sv
      
```

---

# 🛠 Tools Used
- **SystemVerilog**
- **EDA Playground** (simulation)
- **Visual Studio Code** (development)

---
