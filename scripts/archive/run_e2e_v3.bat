@echo off
cd /d E:\sufei-training
set "KMP_DUPLICATE_LIB_OK=TRUE"
set "PYTHONPATH=E:\sufei-training\scripts"
set "PATH=C:\Users\wehao\anaconda3\envs\sufei-tts;C:\Users\wehao\anaconda3\envs\sufei-tts\Library\bin;%PATH%"
C:\Users\wehao\anaconda3\envs\sufei-tts\python.exe E:\sufei-training\scripts\nar_train.py --distill --manifest_override E:\sufei-training\data\train_300_manifest.jsonl --stats_override E:\sufei-training\data\train_300_norm_stats.json --val_manifest E:\sufei-training\data\holdout_20_manifest.jsonl --steps 24000 --batch_size 8 --lr 0.0005 --warmup_steps 500 --log_interval 50 --save_interval 6000 --full_e2e --wandb_project sufei-tts --wandb_name e2e_v3_phoneme_loss > E:\sufei-training\logs\e2e_v3_phoneme.log 2>&1
