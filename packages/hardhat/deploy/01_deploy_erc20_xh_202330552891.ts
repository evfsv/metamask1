import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { deploy } = deployments;

  console.log("🚀 正在部署 MyToken 合约...\n");

  // 构造函数参数
  const name = "MyToken";
  const symbol = "MTK";
  const decimals = 18;
  const initialSupply = 1_000_000; // 100 万

  const { deployer } = await getNamedAccounts();
  console.log("部署者地址:", deployer);

  await deploy("MyToken", {
    from: deployer,
    args: [name, symbol, decimals, initialSupply],
    log: true,
  });

  console.log("📌 MyToken 部署完成");
};

export default func;

// ⭐⭐ 这里是重点：tags 必须跟在 export default 后面
func.tags = ["MockERC20"];
