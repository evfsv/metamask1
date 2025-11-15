// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title 完整的 ERC-20 代币实现
 * @dev 包含标准 ERC-20 接口以及铸币和销毁功能
 */
contract MyToken {
    // 代币基本信息
    string private _name;
    string private _symbol;
    uint8 private _decimals;

    // 代币总量
    uint256 private _totalSupply;

    // 代币余额映射
    mapping(address => uint256) private _balances;

    // 授权额度映射
    mapping(address => mapping(address => uint256)) private _allowances;

    // 合约所有者（用于控制铸币权限）
    address private _contractOwner;  // 重命名以避免冲突

    // 事件定义
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Mint(address indexed to, uint256 value);
    event Burn(address indexed from, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    // 修饰器：只有所有者可以调用
    modifier onlyOwner() {
        require(msg.sender == _contractOwner, "Only owner can call this function");
        _;
    }

    /**
     * @dev 构造函数，初始化代币
     * @param name_ 代币名称
     * @param symbol_ 代币符号
     * @param decimals_ 小数位数
     * @param initialSupply 初始供应量
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint8 decimals_,
        uint256 initialSupply
    ) {
        _name = name_;
        _symbol = symbol_;
        _decimals = decimals_;
        _contractOwner = msg.sender;  // 使用新变量名

        // 将初始供应量分配给合约部署者
        _totalSupply = initialSupply * 10 ** decimals_;
        _balances[msg.sender] = _totalSupply;
        emit Transfer(address(0), msg.sender, _totalSupply);
    }

    // ============ ERC-20 标准接口实现 ============

    /**
     * @dev 返回代币名称
     */
    function name() public view returns (string memory) {
        return _name;
    }

    /**
     * @dev 返回代币符号
     */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    /**
     * @dev 返回代币小数位数
     */
    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /**
     * @dev 返回代币总供应量
     */
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev 返回指定地址的代币余额
     * @param account 要查询余额的地址（重命名参数）
     */
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev 向指定地址转账
     * @param to 收款地址
     * @param value 转账金额
     */
    function transfer(address to, uint256 value) public returns (bool) {
        _transfer(msg.sender, to, value);
        return true;
    }

    /**
     * @dev 从指定地址向另一个地址转账（需要授权）
     * @param from 付款地址
     * @param to 收款地址
     * @param value 转账金额
     */
    function transferFrom(address from, address to, uint256 value) public returns (bool) {
        // 检查授权额度是否足够
        uint256 currentAllowance = _allowances[from][msg.sender];


        // 减少授权额度
        unchecked {
            _allowances[from][msg.sender] = currentAllowance - value;
        }

        // 执行转账
        _transfer(from, to, value);
        return true;
    }

    /**
     * @dev 授权第三方使用指定数量的代币
     * @param spender 被授权地址（重命名参数）
     * @param value 授权金额
     */
    function approve(address spender, uint256 value) public returns (bool) {
        _approve(msg.sender, spender, value);
        return true;
    }

    /**
     * @dev 查询授权额度
     * @param account 代币所有者（重命名参数）
     * @param spender 被授权地址（重命名参数）
     */
    function allowance(address account, address spender) public view returns (uint256) {
        return _allowances[account][spender];
    }

    // ============ 扩展功能：铸币和销毁 ============

    /**
     * @dev 铸造新代币（仅所有者可调用）
     * @param to 接收新代币的地址
     * @param value 铸造金额
     */
    function mint(address to, uint256 value) public onlyOwner returns (bool) {

        _totalSupply += value;
        unchecked {
            _balances[to] += value;
        }

        emit Mint(to, value);
        emit Transfer(address(0), to, value);
        return true;
    }

    /**
     * @dev 销毁代币
     * @param value 销毁金额
     */
    function burn(uint256 value) public returns (bool) {
        address account = msg.sender;
        require(_balances[account] >= value, "ERC20: burn amount exceeds balance");

        unchecked {
            _balances[account] -= value;
            _totalSupply -= value;
        }

        emit Burn(account, value);
        emit Transfer(account, address(0), value);
        return true;
    }

    /**
     * @dev 从指定地址销毁代币（需要授权）
     * @param from 代币来源地址
     * @param value 销毁金额
     */
    function burnFrom(address from, uint256 value) public returns (bool) {
        // 检查授权额度
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= value, "ERC20: burn amount exceeds allowance");

        // 减少授权额度
        unchecked {
            _allowances[from][msg.sender] = currentAllowance - value;
        }

        // 执行销毁
        require(_balances[from] >= value, "ERC20: burn amount exceeds balance");
        unchecked {
            _balances[from] -= value;
            _totalSupply -= value;
        }

        emit Burn(from, value);
        emit Transfer(from, address(0), value);
        return true;
    }

    // ============ 所有权管理 ============

    /**
     * @dev 返回合约所有者
     */
    function owner() public view returns (address) {
        return _contractOwner;  // 返回新变量名
    }

    /**
     * @dev 转让合约所有权
     * @param newOwner 新所有者地址
     */
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "New owner is the zero address");
        address oldOwner = _contractOwner;
        _contractOwner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }

    /**
     * @dev 放弃合约所有权
     */
    function renounceOwnership() public onlyOwner {
        address oldOwner = _contractOwner;
        _contractOwner = address(0);
        emit OwnershipTransferred(oldOwner, address(0));
    }

    // ============ 内部函数 ============

    /**
     * @dev 内部转账函数
     * @param from 付款地址
     * @param to 收款地址
     * @param value 转账金额
     */
    function _transfer(address from, address to, uint256 value) internal {
        require(from != address(0), "ERC20: transfer from the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");

        uint256 fromBalance = _balances[from];
        require(fromBalance >= value, "ERC20: transfer amount exceeds balance");

        unchecked {
            _balances[from] = fromBalance - value;
            _balances[to] += value;
        }

        emit Transfer(from, to, value);
    }

    /**
     * @dev 内部授权函数
     * @param account 代币所有者（重命名参数）
     * @param spender 被授权地址
     * @param value 授权金额
     */
    function _approve(address account, address spender, uint256 value) internal {
        require(account != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[account][spender] = value;
        emit Approval(account, spender, value);
    }
}