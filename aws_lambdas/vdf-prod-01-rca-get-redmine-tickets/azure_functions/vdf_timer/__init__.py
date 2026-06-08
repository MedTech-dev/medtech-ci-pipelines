import logging
import os

# Azure Functions entry point (timer trigger)
# This wrapper calls the existing lambda-style handler to minimize changes.
try:
    import azure.functions as func
except Exception:
    # When running outside of Azure Functions host (local analysis), azure.functions may be missing.
    func = None

from src import lambda_function

logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)


def main(mytimer):
    """Azure Functions timer trigger wrapper.
    mytimer: azure.functions.TimerRequest (when running in Functions host)
    """
    logger.info("Azure Timer triggered")
    event = {}
    try:
        result = lambda_function.lambda_handler(event, None)
        logger.info(f"Handler returned: {result}")
    except Exception as e:
        logger.exception("Error executing handler")
        raise
