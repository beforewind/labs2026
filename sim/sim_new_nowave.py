import sys
import filecmp
import subprocess
import sys
import os


# 主函数
def main():
    #print(sys.argv[0] + ' ' + sys.argv[1] + ' ' + sys.argv[2])

    # 1.将bin文件转成mem文件
    #cmd = r'python ../tools/BinToMem_CLI.py' + ' ' + sys.argv[1] + ' ' + sys.argv[2]
    #f = os.popen(cmd)
    #f.close()

    # 不需要转换，只需要拷贝bin到sim目录，更名 
    #cmd = r'python ../tools/CopyBin_CLI.py' + ' ' + sys.argv[1] + ' ' + sys.argv[2]
    #f = os.popen(cmd)
    #f.close()
    script = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'tools', 'CopyBin_CLI.py')
    cmd = [sys.executable, script, sys.argv[1], sys.argv[2]]
    print(f"Running command: {' '.join(cmd)}")
    result = subprocess.run(cmd)
    if result.returncode != 0:
        print(f"CopyBin_CLI.py failed with exit code {result.returncode}")
        sys.exit(result.returncode)

    # 2.编译rtl文件
    #cmd = r'python compile_rtl.py' + r' ..'
    #f = os.popen(cmd)
    #f.close()
    script = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'compile_rtl.py')
    cmd = [sys.executable, script, '..']
    print(f"Running command: {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=os.path.dirname(os.path.abspath(__file__)))
    if result.returncode != 0:
        print(f"compile_rtl.py failed with exit code {result.returncode}")
        sys.exit(result.returncode)


    # 3.运行
    # vvp_cmd = [r'vvp']
    # vvp_cmd.append(r'out.vvp')
    # print(f"Running command: {' '.join(vvp_cmd)}")
    # process = subprocess.Popen(vvp_cmd)
    # try:
    #     process.wait(timeout=20)
    # except subprocess.TimeoutExpired:
    #     print('!!!Fail, vvp exec timeout!!!')

    vvp_cmd = ['vvp', 'out.vvp']
    print(f"Running command: {' '.join(vvp_cmd)}")
    
    try:
        process = subprocess.Popen(
            vvp_cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        try:
            stdout, _ = process.communicate(timeout=20)
        except subprocess.TimeoutExpired:
            print('!!!Fail, vvp exec timeout!!!')
            process.kill()
            stdout, _ = process.communicate()
            print(stdout)
            sys.exit(1)
    
        print(stdout)
        if process.returncode != 0:
            print(f'!!!Fail, vvp exited with code {process.returncode}!!!')
            sys.exit(process.returncode)
    
    except FileNotFoundError:
        print("!!!Fail, 'vvp' not found in PATH!!!")
        sys.exit(127)


if __name__ == '__main__':
    sys.exit(main())
