@echo off
cd /d E:\sufei-training
set "KMP_DUPLICATE_LIB_OK=TRUE"
set "PYTHONPATH=E:\sufei-training\scripts"
set "PATH=C:\Users\wehao\anaconda3\envs\sufei-tts;C:\Users\wehao\anaconda3\envs\sufei-tts\Library\bin;%PATH%"
C:\Users\wehao\anaconda3\envs\sufei-tts\python.exe E:\sufei-training\scripts\nar_train.py --distill --manifest_override E:\sufei-training\data\train_300_manifest.jsonl --stats_override E:\sufei-training\data\train_300_norm_stats.json --val_manifest E:\sufei-training\data\holdout_20_manifest.jsonl --steps 12000 --batch_size 32 --lr 0.0003 --warmup_steps 200 --log_interval 50 --save_interval 2000 --resume E:\sufei-training\checkpoints\D300fix_step24000_slim.pt --warm_start --freeze_steps 3000 --full_e2e_steps 3000 --w_pitch 2.0 --w_energy 2.0 --wandb_project sufei-tts --wandb_name warmstart_d300fix_freeze3k_e2e_12k > E:\sufei-training\logs\warmstart_train.log 2>&1
