@echo off
cd /d E:\sufei-training
set "KMP_DUPLICATE_LIB_OK=TRUE"
set "PYTHONPATH=E:\sufei-training\scripts"
set "PATH=C:\Users\wehao\anaconda3\envs\sufei-tts;C:\Users\wehao\anaconda3\envs\sufei-tts\Library\bin;%PATH%"
C:\Users\wehao\anaconda3\envs\sufei-tts\python.exe E:\sufei-training\scripts\nar_train.py --distill --manifest_override E:\sufei-training\data\train_300_manifest.jsonl --stats_override E:\sufei-training\data\train_300_norm_stats.json --val_manifest E:\sufei-training\data\holdout_20_manifest.jsonl --steps 24000 --batch_size 8 --lr 0.0005 --warmup_steps 500 --log_interval 50 --save_interval 6000 --resume E:\sufei-training\checkpoints\D300fix_step24000_slim.pt --warm_start --freeze_steps 3000 --full_e2e_steps 3000 --wandb_project sufei-tts --wandb_name warmstart_v2_clean_freeze3k_e2e_24k > E:\sufei-training\logs\warmstart_v2_clean.log 2>&1
