@echo off
cd /d E:\sufei-training
set "KMP_DUPLICATE_LIB_OK=TRUE"
set "PYTHONPATH=E:\sufei-training\scripts"
set "PATH=C:\Users\wehao\anaconda3\envs\sufei-tts;C:\Users\wehao\anaconda3\envs\sufei-tts\Library\bin;%PATH%"
C:\Users\wehao\anaconda3\envs\sufei-tts\python.exe -u E:\sufei-training\scripts\nar_train.py --distill --manifest_override E:\sufei-training\data\train_300_manifest_v2.jsonl --stats_override E:\sufei-training\data\train_300_norm_stats_v2.json --val_manifest E:\sufei-training\data\holdout_20_manifest_v2.jsonl --steps 24000 --batch_size 8 --lr 0.0005 --warmup_steps 500 --log_interval 50 --save_interval 6000 --full_e2e --feature_dir E:\sufei-training\data\paddle_distill_features_v2 --wandb_project sufei-tts --wandb_name clean_v8_fulle2e > E:\sufei-training\logs\clean_v8b.log 2>&1
