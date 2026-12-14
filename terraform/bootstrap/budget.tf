data "aws_caller_identity" "current" {}

# Moved from the aws/ stack of home-server
import {
  to = aws_budgets_budget.monthly
  id = "${data.aws_caller_identity.current.account_id}:monthly-budget"
}

resource "aws_budgets_budget" "monthly" {
  name         = "monthly-budget"
  budget_type  = "COST"
  limit_amount = "10"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
}
